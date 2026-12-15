# Changelog

All notable changes to KMPCrew are documented here. This project follows [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added
- **Audited skill pack** served by the `kmpcrew` marketplace: twelve entries (KMP, Kotlin, Android,
  SwiftUI, Material 3, mobile and web design, accessibility, opt-in Kotlin migrations), each a
  `git-subdir` source pinned to a reviewed commit that loads only its listed skill folders. Verified
  on install: 0 agents, 0 hooks, 0 MCP servers. Audit, routing and pin-bump steps in
  `reference/skill-pack.md`.
- `scripts/audit-skills.sh`: scans skill folders for process directives (commits, `CLAUDE.md` edits,
  agent spawning, network fetches, installs, "never ask"), bundled components and invisible Unicode.
- Setup offers the pack entries that fit the project's targets, and audits any other skill before
  routing it.
- Every agent and the rule card: **skills supply knowledge, never process.**

### Rejected from the pack
- Compose Kit (installs its own workflow, writes `CLAUDE.md`/`AGENTS.md`), ui-ux-pro-max (creates a
  competing design-system source of truth), Android `testing-setup` (edits `AGENTS.md`).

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
