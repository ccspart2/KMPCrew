---
name: status
description: Show KMPCrew's pipeline state — current item and stage, what waits on your approval, open blockers, the newest plan, spec, device, QA and fidelity reports and whether the Orchestrator has read them, and the recommended next command. Read-only.
disable-model-invocation: true
allowed-tools: Read, Bash, Glob, Grep
---

# /kmpcrew:status

Read-only: adopt no persona and modify no file, `.stage` included.

1. If `docs/kmpcrew/` is missing, say so and point to `/kmpcrew:setup`.
2. Read `.stage`, `STATUS.md`, `config.json`; check whether `DESIGN_BRIEF.md`, `NEXT_PROMPT.md` and
   `RESULTS.md` exist and their modification times; list the files in `items/<current item>/`.
3. `git status --short | head -20`, `git branch --show-current`.
4. **Unread reports.** Any report in `items/<current item>/` or `RESULTS.md` that `STATUS.md`'s Last
   cycle does not mention is a loop the Orchestrator has not closed.
5. **Stale stage.** If `.stage` is `code` and `RESULTS.md` is missing or older than `NEXT_PROMPT.md`,
   warn prominently: the write guard is open and a cycle was probably interrupted. Tell the user that
   `/kmpcrew:plan` will restore it (you do not). Same warning for `design` or `qa` with no matching
   work in progress.
6. Report in under 15 lines: item · stage · pending approval · blockers · unread reports · dirty
   files · Claude Design availability (`config.design.available`) · models · **recommended next command** (`/kmpcrew:plan` to
   close a loop or plan, `/kmpcrew:design` for a pending brief, `/kmpcrew:code` for an approved
   prompt, `/kmpcrew:device` or `/kmpcrew:qa` before merge).
