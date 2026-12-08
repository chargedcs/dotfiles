import assert from 'node:assert/strict';
import { once } from 'node:events';
import { createServer } from 'node:http';
import { test } from 'node:test';
import { createChatProxy } from '../assets/scripts/qwen4-chat-proxy.mjs';

async function listen(server, t) {
  server.listen(0, '127.0.0.1');
  await once(server, 'listening');
  t.after(() => server.close());
  return `http://127.0.0.1:${server.address().port}`;
}

test('compacts Llama Chat history, preserves recent turns and reuses the summary', async (t) => {
  const requests = [];
  const upstream = createServer(async (req, res) => {
    const buffers = [];
    for await (const chunk of req) buffers.push(chunk);
    const body = JSON.parse(Buffer.concat(buffers));
    requests.push({ path: req.url, id: req.headers['x-conversation-id'], body });
    assert.equal(req.headers.authorization, 'Bearer local-test');
    res.setHeader('content-type', 'application/json');
    if (req.url === '/apply-template') res.end(JSON.stringify({ prompt: JSON.stringify(body.messages) }));
    else if (req.url === '/tokenize') res.end(JSON.stringify({ tokens: [...body.content].map((ch) => ch.codePointAt(0)) }));
    else if (req.url === '/detokenize') res.end(JSON.stringify({ content: String.fromCodePoint(...body.tokens) }));
    else if (!req.headers['x-conversation-id'] && body.stream === false && body.max_tokens) {
      res.end(JSON.stringify({ choices: [{ message: { content: 'The user likes botany.' } }] }));
    } else {
      res.setHeader('content-type', 'text/event-stream');
      res.end('data: [DONE]\n\n');
    }
  });
  const server = await listen(upstream, t);
  const proxy = await listen(createChatProxy(server, 2048), t);
  const system = { role: 'system', content: 'Be concise.' };
  const question = { role: 'user', content: 'What do I like?' };
  const short = [system, question];
  const long = [system, ...Array.from({ length: 12 }, (_, i) => ({
    role: i % 2 === 0 ? 'user' : 'assistant', content: `Turn ${i}: ${'botany '.repeat(24)}`,
  })), question];
  const send = async (messages, id, tools) => {
    const headers = { 'content-type': 'application/json', authorization: 'Bearer local-test' };
    if (id) headers['x-conversation-id'] = id;
    const reply = await fetch(`${proxy}/v1/chat/completions`, {
      method: 'POST', headers, body: JSON.stringify({ messages, tools, stream: true }),
    });
    assert.equal(await reply.text(), 'data: [DONE]\n\n');
  };
  await send(short, 'short');
  assert.equal(requests.length, 1);
  assert.deepEqual(requests.at(-1).body.messages, short);
  await send(long, undefined);
  assert.equal(requests.length, 2);
  assert.deepEqual(requests.at(-1).body.messages, long);
  await send(long, 'tools', [{ type: 'function' }]);
  assert.equal(requests.length, 3);
  assert.deepEqual(requests.at(-1).body.messages, long);
  await send(long, 'long');
  const compacted = requests.at(-1).body.messages;
  assert.deepEqual(compacted[0], system);
  assert.match(compacted[1].content, /The user likes botany/);
  assert.deepEqual(compacted.slice(-5), long.slice(-5));
  assert.equal(long.length, 14);
  const countSummaries = () => requests.filter((x) => x.path === '/v1/chat/completions' && x.body.stream === false).length;
  const firstCount = countSummaries();
  assert.ok(firstCount >= 1);
  await send([...long, { role: 'assistant', content: 'Botany.' }, question], 'long');
  assert.equal(countSummaries(), firstCount);
  const edited = long.map((x, i) => i === 1 ? { ...x, content: 'Different first turn.' } : x);
  await send(edited, 'long');
  assert.ok(countSummaries() > firstCount);
});
