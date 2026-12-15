---
name: qa
description: Run KMPCrew's QA gate on the current diff without going through the Orchestrator — spawns the QA lead, which tests every declared target, dispatches five parallel reviewers, runs mutation checks in a scratch copy, and writes docs/kmpcrew/items/<item>/qa-rN.md. Reports; never fixes.
disable-model-invocation: true
argument-hint: "[item id] [--scope <git range>]"
allowed-tools: Read, Write, Bash, Grep, Glob, Agent
---

# /kmpcrew:qa

A launcher, not a persona. The QA lead runs as its own agent on its configured model.

1. If `docs/kmpcrew/` does not exist, stop and point to `/kmpcrew:setup`.
2. Item id from `$ARGUMENTS`, else `STATUS.md`'s current item; ask if neither names one. Scope:
   `--scope` if given, else the diff against `config.git.base` plus untracked files.
3. Read `docs/kmpcrew/.stage`. If it says `code`, a Coder may still be writing: say so and stop.
   Otherwise remember the value and write `qa`.
4. Spawn the `qa` agent (listed as `kmpcrew:qa`) with the model in `config.models.qa` and this
   brief: the plugin root `${CLAUDE_PLUGIN_ROOT}`, the item, the scope, the round number (one more
   than the highest `items/<item>/qa-r*.md`).
5. When it reports, write `review` to `.stage` first. Then read `items/<item>/qa-rN.md` (the file)
   and present the recommendation, Blocking and Should-fix rows, mutation results and the manual
   scenarios. Do not write `STATUS.md`.
6. Remind the user that Blocking findings go back to `/kmpcrew:plan` for a correction plan, never
   straight to the Coder.
