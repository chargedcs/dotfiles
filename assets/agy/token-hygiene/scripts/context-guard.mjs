import fs from 'node:fs';
import path from 'node:path';

// Zero-token PreInvocation guard: reads only the last 64 KiB of transcript.jsonl
// and emits a one-time notice per threshold bucket (150k, 250k, 350k tokens).
const TAIL_BYTES = 65536;
const THRESHOLDS = [
  { bucket: 3, tokens: 350000, label: '350k' },
  { bucket: 2, tokens: 250000, label: '250k' },
  { bucket: 1, tokens: 150000, label: '150k' },
];

function emit(obj) {
  process.stdout.write(JSON.stringify(obj));
}

function readLatestContextTokens(transcriptPath) {
  if (!transcriptPath) return 0;
  let fd;
  try {
    const size = fs.statSync(transcriptPath).size;
    if (size === 0) return 0;
    const len = Math.min(size, TAIL_BYTES);
    const buf = Buffer.allocUnsafe(len);
    fd = fs.openSync(transcriptPath, 'r');
    const bytesRead = fs.readSync(fd, buf, 0, len, size - len);
    const lines = buf.toString('utf8', 0, bytesRead).split('\n');
    // Skip possibly truncated first line when seeking mid-file.
    const start = size > TAIL_BYTES ? 1 : 0;
    for (let i = lines.length - 1; i >= start; i--) {
      const line = lines[i].trim();
      if (!line || (!line.includes('input_tokens') && !line.includes('cache_read_tokens'))) continue;
      try {
        const o = JSON.parse(line);
        const total = (Number(o.input_tokens) || 0) + (Number(o.cache_read_tokens) || 0);
        if (total > 0) return total;
      } catch {
        // Ignore partial trailing line.
      }
    }
  } catch {
    return 0;
  } finally {
    if (fd !== undefined) {
      try { fs.closeSync(fd); } catch {}
    }
  }
  return 0;
}

function bucketFor(tokens) {
  for (const t of THRESHOLDS) {
    if (tokens >= t.tokens) return t;
  }
  return { bucket: 0, tokens: 0, label: '' };
}

function readState(statePath) {
  try {
    const data = JSON.parse(fs.readFileSync(statePath, 'utf8'));
    return data && typeof data === 'object' ? data : {};
  } catch {
    return {};
  }
}

function writeState(statePath, state) {
  try {
    fs.mkdirSync(path.dirname(statePath), { recursive: true });
    const tmp = `${statePath}.${process.pid}.tmp`;
    fs.writeFileSync(tmp, JSON.stringify(state));
    fs.renameSync(tmp, statePath);
  } catch {
    // Non-fatal; fail open.
  }
}

function main() {
  let raw = '';
  try {
    raw = fs.readFileSync(0, 'utf8');
  } catch {
    return emit({});
  }
  let payload;
  try {
    payload = JSON.parse(raw);
  } catch {
    return emit({});
  }

  const tokens = readLatestContextTokens(payload.transcriptPath);
  const { bucket, label } = bucketFor(tokens);
  const key = payload.conversationId || payload.transcriptPath || '';
  const artifactDir = payload.artifactDirectoryPath;
  if (!key || !artifactDir) return emit({});

  const statePath = path.join(artifactDir, 'scratch', '.context_guard_state.json');
  const state = readState(statePath);
  const prev = Number(state[key]) || 0;

  // Reset silently after /compact drops context into a lower bucket.
  if (bucket < prev) {
    state[key] = bucket;
    writeState(statePath, state);
    return emit({});
  }
  if (bucket === 0 || bucket <= prev) return emit({});

  state[key] = bucket;
  writeState(statePath, state);

  const approxK = Math.round(tokens / 1000);
  const advice =
    bucket >= 3
      ? 'Run `/compact` or start a fresh session soon to avoid ~500k auto-compaction.'
      : bucket === 2
        ? 'Consider `/compact` before the next phase, or move the next task to a fresh chat.'
        : 'Consider `/compact` at the next phase shift to save quota and latency.';

  const userMarkdown = `> **Context guard:** Active context reached **~${approxK}k tokens** (>${label}). ${advice}`;
  const modelNote =
    `Context guard (~${approxK}k tokens): Keep replies tight, use outline/slice reads instead of full files, ` +
    `delegate any image/screenshot inspection to a subagent, and briefly mention /compact or a fresh session when appropriate.`;

  return emit({
    injectSteps: [
      {
        systemMessage: {
          systemMessage: modelNote,
          metadata: {
            user_markdown: userMarkdown,
          },
        },
      },
    ],
    terminationBehavior: '',
  });
}

try {
  main();
} catch {
  emit({});
}
