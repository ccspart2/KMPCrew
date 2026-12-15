# Product

Owned by the Orchestrator. A product decision made in conversation is not made until it is written here.

## Promise
One sentence: what this app does for whom. The tiebreaker for every balanced decision.

## Targets
The platforms this product ships to, from `profile.md`, and anything that must differ between them on purpose.

## Objects
The nouns of the app and the rules that bind them.

## Non-negotiables
Every agent treats each line as merge-blocking. QA checks all of them on every review.
Keep only the platform lines for targets the project declares.

- Android touch targets are at least 48×48 dp with at least 8 dp between touch targets.
- iOS touch targets are at least 44×44 pt.
- Desktop and web: every interactive element is reachable and operable by keyboard, with visible focus.
- No state is conveyed by colour alone.
- Text honours the system font size (sp on Android, Dynamic Type on iOS).
- Every gesture-driven operation is reachable by a non-gesture path.
- `commonMain` contains no platform API; platform code lives behind a boundary the plan names.
- Every declared target builds, and its tests compile and pass, before merge.
- <!-- domain invariants, e.g. "Money is integer cents; totals sum exactly." -->

## Screens
| Screen | Purpose | Targets | Spec |
|---|---|---|---|

## Decisions
| Date | Decision | Reason |
|---|---|---|
