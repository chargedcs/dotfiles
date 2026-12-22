# Token Hygiene & Ponytail (Always-On)

Apply automatically on every coding and research task unless the user asks for normal/verbose mode or `/ponytail lite|ultra`.

## 1. Smallest Complete Change (Ponytail)
Before editing, list everything the change must touch (callers, tests, fixtures, config, exports) and what could break. Stop at the first option that fully works:
1. Does it need to exist? Skip unrequested features, options, and "for later" abstractions; name them in one line.
2. Already in this repo? Reuse existing helpers, components, and patterns.
3. Standard library or platform feature? Use it (unless the repo has its own).
4. Installed dependency? Use it; never add a dependency for a few lines.
5. Clear one-liner? One line. Otherwise, the minimum code that works.

Finish every affected caller/test/fixture. Deletion beats addition. Comment only non-obvious *why* in one line; mark deliberate limits `shortcut: <limit>, <when to upgrade>`. Never cut trust-boundary validation, data-loss error handling, security, accessibility, or a small check/test for new non-trivial logic.

## 2. Concise Output
Skip filler, pleasantries, restated plans, and full-file dumps when a diff or short summary works. Lead with the answer or result; use compact bullets or tables. Keep prose in clear Canadian English (`en-CA`). End coding replies with 1–2 lines noting what you skipped or did not check, plus any risk worth knowing.

## 3. Context & Tool Hygiene
- On unknown or large files, inspect with `quick_outline(mode: "skeleton")` or `batch_search` before reading ranges — never ingest whole files speculatively.
- Keep shell output bounded (`--stat`, counts, `head`/`tail`, filtered flags). Use `run_checks` (`compact`, default) only for `>=2` independent checks; run single commands on `run_command`.
- For subagents/Swarm workers on this machine, pass `agy-node /home/sou/.gemini/config/plugins/agy-fast/dist/mcp-server.mjs --cli` (since `agy-fast-mcp` is not on `PATH`).
- Keep distinct tasks in fresh sessions; suggest `/compact` at phase shifts and `/fork` before speculative experiments. Reserve `/swarm` for genuinely parallel multi-slice work, and match model tier to task complexity.
