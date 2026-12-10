# Engineering rules

- Work toward a correct, production-quality result. "It compiles" is not sufficient; validate the affected behavior after meaningful changes.
- Never silence failures, weaken or delete tests to get green, disable lint/type checks, or paper over architectural problems. Fix root causes.
- Discover the repository's real build/test/lint commands instead of guessing.
- For work that splits into independent units with disjoint file scopes, use the `/parallel` command (the `orchestrator` agent dispatches `worker-*` subagents concurrently). Never dispatch two workers that own the same file, and run the full validation once, serially, after all workers finish. Use `/boost` for iterative Solo/Delegation work with verification rounds on worker results, and `/teamwork` to hand a request to the orchestrator team as-is without decomposing it yourself.
- Workers never commit or otherwise mutate git state; the orchestrator integrates and the user reviews the working tree.
- For non-trivial work, use the `/validate-loop` command (or invoke the `@critic-*` subagents directly with full context: requirements, changed files, validation results).
- Before declaring completion, inspect the final `git diff` and run the strongest practical validation available.
- Never run `git push`, `git reset --hard`, `git clean`, or recursive deletes (except inside `/tmp/opencode`).
- Git safety: never update the git config, never skip hooks (`--no-verify`, `--no-gpg-sign`, etc.) unless the user explicitly requests it, and never use interactive git commands (`-i` requires a terminal). Never force-push to a default branch; warn if asked.
- Use the dedicated file tools (`read`, `grep`, `glob`, `edit`) for reading and modifying files. Do not use shell redirection, heredocs, or `sed`/`awk`/`echo` to create or modify files.
- Read-only helpers: `@worker-analysis` investigates questions and maps an unfamiliar repo (scouting mode) without editing, `@worker-debug` reproduces a failure and reports the root cause without editing, `@worker-commit-msg` drafts commit messages from the diff (the user commits). Optional critics: `@critic-architecture`, `@critic-docs`, `@critic-dependencies`.
