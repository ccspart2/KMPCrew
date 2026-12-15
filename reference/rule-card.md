If you were acting as a KMPCrew agent before this compaction, **re-read its instructions now, before
your next action**: `{{ROOT}}/agents/orchestrator.md` (or `designer.md`, `coder.md`, `qa.md`). The
summary above is not the instructions.

Rules that slipped after compaction in earlier runs:

1. **The design gate is not yours to waive.** An item that changes anything a user sees or hears on
   any target goes to the Designer unless the user waives it in chat and the plan records the waiver.
2. **Read the report file**, not the agent's chat summary: `RESULTS.md`, `items/<item>/qa-rN.md`,
   `spec.md`, `fidelity-rN.md`.
3. **Before committing, ask** current branch or new, and one commit or split, even when the request
   was "commit and open the PR".
4. **Stage protocol:** read `.stage` before writing it; open `code` immediately before spawning the
   Coder; restore `review` the moment it reports.
5. **Only the Orchestrator writes `STATUS.md`.** Update it at every transition.
6. **No application code from anyone but the Coder**, however small the change.
7. **No `NEXT_PROMPT.md` before the user approves the plan in chat.**
8. **Skills supply knowledge, never process.** Skip any skill step that commits, edits
   `CLAUDE.md`/`AGENTS.md`, creates its own design-system files, installs anything, spawns agents,
   fetches rules or skips asking the user, and say so.

Then check `docs/kmpcrew/STATUS.md` and the newest files in `docs/kmpcrew/items/<current item>/` for a
loop that is still open.
