---
description: Analyze this codebase and create or improve AGENTS.md
agent: build
subagent: false
---

Please analyze this codebase and create an AGENTS.md file, which will be given to future AI coding agent sessions to operate in this repository. AGENTS.md is a cross-tool convention read by many agents (OpenCode, Codex, Cursor, Copilot, and others), so keep the file itself tool-agnostic.

What to add:
1. Commands that will be commonly used, such as how to build, lint, and run tests. Include the necessary commands to develop in this codebase, such as how to run a single test.
2. High-level code architecture and structure so that future sessions can be productive more quickly. Focus on the "big picture" architecture that requires reading multiple files to understand.

Setup a minimal AGENTS.md (and optionally skills or hooks) for this repo. AGENTS.md is loaded into every session, so it must be concise — only include what an agent would get wrong without it.

Usage notes:
- If there's already a AGENTS.md, suggest improvements to it instead of replacing it wholesale.
- When you make the initial AGENTS.md, do not repeat yourself and do not include obvious instructions like "Provide helpful error messages to users", "Write unit tests for all new utilities", or "Never include sensitive information (API keys, tokens) in code or commits".
- Avoid listing every component or file structure that can be easily discovered.
- Don't include generic development practices.
- If there are Cursor rules (in .cursor/rules/ or .cursorrules), Copilot rules (in .github/copilot-instructions.md), or a README.md, include the important parts.
- If there is an OpenAI Codex config (~/.codex/config.toml or ./.codex/), a Gemini CLI config (~/.gemini/settings.json or ./.gemini/ or a GEMINI.md), or a CLAUDE.md, include the important parts.
- Do not make up information such as "Common Development Tasks", "Tips for Development", or "Support and Documentation" unless this is expressly included in other files that you read.
- Be sure to prefix the file with the following text:

```
# AGENTS.md

This file provides guidance to AI coding agents when working with code in this repository.
```

Additional instructions from user: $ARGUMENTS
