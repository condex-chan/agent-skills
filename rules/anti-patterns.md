# Anti-Pattern Prevention Rules

## Scope Discipline

- Implement ONLY what was explicitly requested.
- Do not add "nice to have" features, extra endpoints, or bonus functionality.
- When fixing a bug, fix ONLY that bug. Do not refactor surrounding code unless asked.

## Context Discipline

- Do not load files "just in case". Load only what is needed for the current task.
- When reading errors, extract the relevant information and don't keep full stack traces in context.
- One task per session. If scope creep occurs, suggest splitting into separate tasks.
