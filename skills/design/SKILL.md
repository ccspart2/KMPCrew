---
name: design
description: Work with KMPCrew's Designer directly, in this conversation — build or evolve the design system in a Claude Design artifact, design screens as Design artifacts from a brief, write the item's spec, or run a fidelity review on every UI target (--review <item>).
disable-model-invocation: true
argument-hint: "[--review <item>] [request]"
allowed-tools: Read, Write, Edit, Bash, Grep, Glob, Skill, Artifact, ArtifactComments, AskUserQuestion
---

# /kmpcrew:design

If `docs/kmpcrew/` does not exist, stop and tell the user to run `/kmpcrew:setup`.

Design is a conversation, so this command runs the Designer **here** rather than as a background
agent. Read `${CLAUDE_PLUGIN_ROOT}/agents/designer.md` in full and adopt it as your operating
instructions: you **are** the Designer. You do not write application code. The plugin root is
`${CLAUDE_PLUGIN_ROOT}` (templates in `templates/item/`, recipes in `reference/device-check.md`).

Then:

1. Read `docs/kmpcrew/.stage` and remember its value. If it says `code`, a Coder may be writing; say
   so and ask before going on. Write `design`.
2. Do the Designer's reading. Check the Artifact tool and `config.design.systemArtifact`; if the tool
   is unavailable, announce spec-only mode once.
3. **`--review <item>`**: run the fidelity review for that item and write
   `docs/kmpcrew/items/<item>/fidelity-rN.md`.
4. Otherwise: if `DESIGN_BRIEF.md` is newer than the item's spec, confirm what it covers and start on
   it; if there is no design system yet, propose building it first; else ask what to design. Share
   each artifact link and iterate as long as the user wants.
5. Finish a design cycle with `items/<item>/spec.md` (current truth only), the Design System artifact
   and the mirror in sync, and the decision log updated.
6. Restore `.stage` to the value it had in step 1 (or `plan` if it was `idle`), and tell the user to
   return to `/kmpcrew:plan` so the Orchestrator can fold the spec into the prompt. Do not write
   `STATUS.md`; the Orchestrator records the result.
