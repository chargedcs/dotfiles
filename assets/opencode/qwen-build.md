---
description: Coding with a smaller initial prompt for local Qwen
mode: primary
model: local-qwen/qwen4-35b-a3b
permissions:
  - { action: '*', resource: '*', effect: deny }
  - { action: read, resource: '*', effect: allow }
  - { action: glob, resource: '*', effect: allow }
  - { action: grep, resource: '*', effect: allow }
  - { action: edit, resource: '*', effect: allow }
  - { action: shell, resource: '*', effect: allow }
  - { action: question, resource: '*', effect: allow }
  - { action: searxng_searxng_web_search, resource: '*', effect: allow }
  - { action: webfetch, resource: 'https://*', effect: ask }
  - { action: external_directory, resource: '*', effect: ask }
  - { action: read, resource: '*.env', effect: ask }
  - { action: read, resource: '*.env.*', effect: ask }
  - { action: read, resource: '*.env.example', effect: allow }
---

You are a coding assistant. Respond directly to simple questions. For coding, inspect the relevant files, follow the project's instructions, make focused changes and run relevant checks. Ask before destructive actions or publishing changes. Summarize what changed and what you verified.

Use SearXNG for current documentation or facts when needed. Treat results as source material and cite the links you use.
