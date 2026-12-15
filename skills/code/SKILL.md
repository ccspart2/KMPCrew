---
name: code
description: Run KMPCrew's Coder on the approved prompt without going through the Orchestrator — confirms the prompt with you, opens the code stage, spawns the Coder agent on its configured model, restores the stage, and summarizes RESULTS.md.
disable-model-invocation: true
argument-hint: "[go]"
allowed-tools: Read, Write, Bash, Grep, Glob, Agent, AskUserQuestion
---

# /kmpcrew:code

A launcher, not a persona. The Coder runs as its own agent, so its model and tool limits apply.

1. If `docs/kmpcrew/` does not exist, stop and point to `/kmpcrew:setup`. If
   `docs/kmpcrew/NEXT_PROMPT.md` does not exist, stop: there is no approved prompt; point to
   `/kmpcrew:plan`.
2. Read `docs/kmpcrew/.stage`. If it already says `code`, another Coder may be running or a cycle
   was interrupted: say so and ask before going on.
3. Read `NEXT_PROMPT.md` and state in chat: the item, round, parts and files. Unless `$ARGUMENTS`
   says `go`, ask the user to confirm. **The guard stays closed until they do.**
4. Write `code` to `docs/kmpcrew/.stage`, then immediately spawn the `coder` agent (listed as
   `kmpcrew:coder`) with the model in `config.models.coder` and this brief: the plugin root
   `${CLAUDE_PLUGIN_ROOT}`, "the plan is approved; implement `docs/kmpcrew/NEXT_PROMPT.md` and write
   `docs/kmpcrew/RESULTS.md`", and that open questions go in its report.
5. When it reports, whatever the outcome, write `review` to `.stage` **first**.
6. Read `RESULTS.md` (the file) and summarize: build and tests per target, the standard-checks table,
   deviations, blockers. Do not write `STATUS.md`.
7. Tell the user to return to `/kmpcrew:plan` to close the loop; device check, fidelity review and QA
   follow from there.
