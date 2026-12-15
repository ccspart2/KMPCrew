# Changelog

All notable changes to KMPCrew are documented here. This project follows [Semantic Versioning](https://semver.org/).

## [0.1.0] - unreleased

First version: a fresh rewrite of droidCrew for Kotlin Multiplatform. Not yet run end to end; see
`docs/TEST-PLAN.md`.

### The crew
- **Orchestrator** (opus): the long-lived main session. Plans, enforces the design gate, writes the
  single prompt, spawns every other agent, runs device checks, and is the only writer of `STATUS.md`.
- **Designer** (opus): the design system as a Claude Design artifact mirrored to the repo, a Design
  artifact per item, specs with platform differences, fidelity reviews per target.
- **Coder** (sonnet): Kotlin in the named source sets and Swift when listed; builds and tests every
  named target.
- **QA** (opus): five parallel reviewers, adding **platform boundaries**; mutation checks in a scratch
  copy; per-round reports.

### Commands
`/kmpcrew:setup`, `:plan`, `:design`, `:code`, `:qa`, `:device`, `:status`. `:code` and `:qa` are
launchers that spawn real agents, so the configured model and tool limits apply.

### Lessons carried over from droidCrew's production run
- A `SessionStart` hook re-prints the rule card after every compaction.
- The write guard also checks Bash commands.
- `.stage` is read before it is written, and the code stage opens only after confirmation.
- Only the Orchestrator writes `STATUS.md`, so a later write can never hide a report.
- Setup honours `CLAUDE_CONFIG_DIR`, detects conflicting process documents, reuses an existing design
  document and plan path instead of duplicating them, and records the base branch.
- Every config key is read by something.
- Discovery greps are a script with positive controls that marks hits new or pre-existing.
- Device checks are a defined procedure; screen readers are manual scenarios.
- Reports keep their rounds.
