# NEXT_PROMPT: <item> <title> (round N)

**Backlog item:** · **Written:** YYYY-MM-DD · **Branch:** · **Plan:** <path>
**KMPCrew plugin root:** <path>

## What this is
## What this does NOT cover

## Read these files in full before writing any code
1. `CLAUDE.md`
2. `docs/kmpcrew/PRODUCT.md` (Non-negotiables)
3. The design mirror §…
4. `docs/kmpcrew/profile.md`
5. Skills to load: … · Skills to skip this item: …
6. Files: …

## Design spec (inline)

## Part 1:
**Files:** · **Source set:** · **Rule:** · **Do not:**

## Tests
| Target | Test task | What must be asserted |
|---|---|---|
Expected count: N–M from a verified baseline of B. (Corrections: RED first; record the failing output.)

## Verification: run these exactly
```bash
# per target, from profile.md
<plugin root>/scripts/standard-checks.sh --base <base> --theme <fragment>
```
Standard checks are discovery: report what they print.
Assertion greps (this change is what makes them true):
| Grep | Expected | Because |
|---|---|---|

## Blockers to raise rather than resolve

## Git
Commit nothing, push nothing, create no branches. Leave the tree dirty and describe what changed.
