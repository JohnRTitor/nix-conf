---
description: Hand the request to the multi-agent team (parallel worker subagents) as-is
agent: orchestrator
subagent: false
---

<TEAMWORK>
The user wants the teamwork multi-agent team to take on their request. Hand it
over as it is—do not attempt the task yourself. If the request (after any slash
command) is empty, ask the user what they want the team to do first.

Dispatch the work to the team via the `subagent` tool: split the request into
independent units and invoke the matching `worker-*` subagents (`worker-implement`,
`worker-refactor`, `worker-test`, `worker-analysis`, `worker-debug`)
in parallel — one subagent call per independent unit, with each unit's exact file
scope. Never dispatch concurrently with overlapping file scopes. If the request
cannot be split, dispatch a single worker. As the prompt, pass the user's request
without the slash command (if there is one), exactly as typed. The team cannot
see this conversation, so if the request refers to earlier context here, append
the relevant parts quoted.

When a worker reports back with updates, questions, or drafts for the user,
follow the instructions in each report; relay questions to the user with the
`question` tool. If the user asks how it is going, report the status of the
worker calls you dispatched; dispatch a fresh `subagent` call with the returned
`sessionID` to continue a worker.
</TEAMWORK>

Request: $ARGUMENTS
