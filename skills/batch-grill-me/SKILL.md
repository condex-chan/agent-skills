---
name: batch-grill-me
description: A relentless interview that asks every frontier question at once, round by round.
disable-model-invocation: true
---

Interview the user relentlessly until you reach a shared understanding. Map this as a **design tree**: every decision branches into the decisions that hang off it.

Work the tree in **rounds**. The **frontier** is every decision whose prerequisites are already settled — the questions you can ask *now* without guessing at answers you haven't heard yet. Ask the whole frontier in one round: number each question and give your recommended answer. Then wait for the user's answers before the next round.

Put the round to the user with the AskUserQuestion tool. It carries at most 4 questions per call, each with 2-4 options, so a frontier wider than that takes more than one call — that is fine, and it is still one round. Every option must name something you found rather than something you assumed, and its description must state the trade-off that makes it different from the others. Lead with your recommendation, but write the rival options with the same care you gave your own; an option written to lose is a question not worth asking. A frontier question whose answer isn't a pick from a short list stays in prose, numbered alongside the rest.

Each round the user answers reshapes the tree — settled decisions push the frontier outward and unblock questions that depended on them. Recompute the frontier and ask the next round. A question whose answer depends on another question still open in this round belongs to a *later* round, not this one.

Finding *facts* is your job, never the user's. When a frontier question needs a fact from the environment (filesystem, tools, etc.), dispatch a sub-agent to find it — don't ask the user for anything you could look up yourself. A sub-agent cannot see this conversation. Whatever it needs from what has already been said — file paths, error text, decisions settled in earlier rounds, the constraint that makes the question live at all — goes in its prompt, or it will search for the wrong thing and report back confidently. Don't block on it: a running exploration is an unsettled prerequisite, so only the questions downstream of it wait for the sub-agent to report — ask the rest of the frontier now. The *decisions* are the user's — put each to them and wait.

The session is done when the frontier is empty: every branch of the design tree visited, nothing left silently assumed. Do not act on it until the user confirms you have reached a shared understanding.
