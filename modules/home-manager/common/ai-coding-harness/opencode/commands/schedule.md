---
description: Run an instruction on a recurring schedule or as a one-time timer
subagent: false
---

Please use the automation tool to create a schedule as specified by the user, e.g. `Schedule a one-shot timer or a recurring cron job that sends notifications in the background.`

- One-shot timer: create an automation with trigger `at` (or `in …` for a relative delay) whose prompt is the instruction to run.
- Recurring instruction: create an automation with trigger `every` or a `cron` expression whose prompt is the instruction to run.
- Creating a schedule returns immediately and does not pause execution.
- Avoid the :00 and :30 minute marks when the requested time is approximate ("every morning around 9" → `57 8 * * *`, "hourly" → `7 * * * *`): fleet-wide, everyone else's 9:00 jobs land at the same instant. Use minute 0 or 30 only when the user names that exact time ("at 9:00 sharp").
- If the user did not specify when the instruction should run, ask them (via the question tool) instead of guessing.

The user's request: $ARGUMENTS
