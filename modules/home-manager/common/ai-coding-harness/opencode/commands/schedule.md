---
description: Run an instruction on a recurring schedule or as a one-time timer
subagent: false
---

Please use the automation tool to create a schedule as specified by the user, e.g. `Schedule a one-shot timer or a recurring cron job that sends notifications in the background.`

- One-shot timer: create an automation with trigger `at` (or `in …` for a relative delay) whose prompt is the instruction to run.
- Recurring instruction: create an automation with trigger `every` or a `cron` expression whose prompt is the instruction to run.
- Creating a schedule returns immediately and does not pause execution.
- If the user did not specify when the instruction should run, ask them (via the question tool) instead of guessing.

The user's request: $ARGUMENTS
