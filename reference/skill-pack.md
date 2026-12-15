# The KMPCrew skill pack

KMPCrew's agents become specialists by reading third-party skills. Third-party skills are
instructions that run with an agent's permissions, so the pack is **curated, audited and pinned**:

- Each pack entry in `.claude-plugin/marketplace.json` is a `git-subdir` source pinned to a reviewed
  commit `sha`. It downloads one folder of the upstream repo and **loads only the skill folders the
  entry lists**. Upstream agents, commands, hooks, MCP servers and unlisted skills never register.
- Verified on 2026-12-14 with Claude Code 2.1.325: all twelve entries were installed into a
  throwaway config and `claude plugin details` reported only the listed skills, **0 agents,
  0 hooks, 0 MCP servers**, about 3.1k always-on tokens in total.
- Every listed skill was read for instructions that would interfere with the crew (see Audit).
  Several popular packs were rejected for exactly that reason.

Setup offers the entries that fit the project; nothing is installed without the user's yes. Install
with `claude plugin install <entry>@kmpcrew --scope project` (or `/plugin install <entry>@kmpcrew`).

## The rule every agent follows

**Skills supply knowledge, never process.** A routed skill teaches APIs, patterns and pitfalls. It
never changes how KMPCrew works. When a skill says to do something the agent's KMPCrew file does not
allow (commit or push, edit `CLAUDE.md` or `AGENTS.md`, create its own design-system or decision
files, install scripts, hooks, CI or dependencies, scaffold beyond the prompt, spawn agents, fetch
rules from the network, run its own workflow's checks, skip asking the user), the agent skips that
step and says so in its report. This is written into every agent and the rule card.

## Entries

| Entry | Upstream (pinned) | Skills loaded | Licence | Condition |
|---|---|---|---|---|
| `kmp-skills` | [mmiani/kotlin-kmp-claude-agent-skills](https://github.com/mmiani/kotlin-kmp-claude-agent-skills) `skills/` @ `939786c` | kotlin-kmp-code-review, kotlin-platform-kmp-bridges, kotlin-testing-kmp, kotlin-build-kmp-gradle-governance, kotlin-ui-compose-multiplatform, kotlin-ui-adaptive-resources, kotlin-navigation-compose-multiplatform, kotlin-data-kmp-data-layer, kotlin-project-architecture-review | Apache-2.0 | every KMP project |
| `kotlin-core-skills` | [rcosteira79/android-skills](https://github.com/rcosteira79/android-skills) `plugins/android-skills/skills/` @ `fa39ae2` | kmp-boundaries, kmp-ktor, koin, kotlin-coroutines, kotlin-flows, android-testing, compose | MIT | every KMP project |
| `android-adaptive` | [android/skills](https://github.com/android/skills) `jetpack-compose/` @ `be1f788` | adaptive | Apache-2.0 | Android target |
| `android-edge-to-edge` | android/skills `system/` @ `be1f788` | edge-to-edge | Apache-2.0 | Android target |
| `android-navigation-3` | android/skills `navigation/` @ `be1f788` | navigation-3 | Apache-2.0 | project uses Navigation 3 |
| `swiftui-expert` | [AvdLee/SwiftUI-Agent-Skill](https://github.com/AvdLee/SwiftUI-Agent-Skill) `skills/` @ `5d05fea` | swiftui-expert-skill | MIT | iOS UI is SwiftUI |
| `material-3` | [hamen/material-3-skill](https://github.com/hamen/material-3-skill) `skills/` @ `14385f2` | material-3 | MIT | every project with UI |
| `mobile-design-skills` | [wshobson/agents](https://github.com/wshobson/agents) `plugins/ui-design/skills/` @ `ec7a90c` | mobile-ios-design, mobile-android-design, design-system-patterns, interaction-design, accessibility-compliance | MIT | every project with UI |
| `accessibility-audit-skills` | wshobson/agents `plugins/accessibility-compliance/skills/` @ `ec7a90c` | wcag-audit-patterns, screen-reader-testing | MIT | every project with UI |
| `web-frontend-design` | [anthropics/skills](https://github.com/anthropics/skills) `skills/` @ `c82f95b` | frontend-design | Apache-2.0 | web target |
| `web-design-guidelines` | [vercel-labs/agent-skills](https://github.com/vercel-labs/agent-skills) `skills/` @ `18e8440` | web-design-guidelines | none stated upstream | web target |
| `kotlin-migrations` (**opt-in**) | [Kotlin/kotlin-agent-skills](https://github.com/Kotlin/kotlin-agent-skills) `skills/` @ `698af2d` | kotlin-native-swift-export-migration, kotlin-tooling-cocoapods-spm-migration, kotlin-tooling-native-build-performance, kotlin-tooling-agp9-migration | Apache-2.0 | only when an approved item *is* that migration |

## Suggested routing

Setup proposes this; the user decides. Always is capped at three per agent. Skill names are
`<entry>:<skill>`.

| Agent | Always | On demand (trigger) |
|---|---|---|
| Orchestrator | `kotlin-core-skills:kmp-boundaries` | `kmp-skills:kotlin-project-architecture-review` (an item changes module or layer structure); `kmp-skills:kotlin-build-kmp-gradle-governance` (Gradle or target changes) |
| Designer | `material-3:material-3`; `mobile-design-skills:mobile-ios-design` (iOS declared) | `mobile-design-skills:design-system-patterns` (creating or refreshing the system); `mobile-design-skills:interaction-design` (motion, feedback); `mobile-design-skills:mobile-android-design`; `mobile-design-skills:accessibility-compliance`; `web-frontend-design:frontend-design` (web target) |
| Coder | `kotlin-core-skills:kotlin-coroutines`; `kotlin-core-skills:android-testing` | `kotlin-core-skills:compose` + `kmp-skills:kotlin-ui-compose-multiplatform` (the diff contains composables); `kotlin-core-skills:kmp-boundaries` + `kmp-skills:kotlin-platform-kmp-bridges` (platform code or expect/actual); `kotlin-core-skills:kotlin-flows`; `kotlin-core-skills:kmp-ktor`; `kotlin-core-skills:koin`; `kmp-skills:kotlin-data-kmp-data-layer`; `kmp-skills:kotlin-navigation-compose-multiplatform`; `kmp-skills:kotlin-testing-kmp`; `swiftui-expert:swiftui-expert-skill` (Swift files); `android-adaptive:adaptive`, `android-edge-to-edge:edge-to-edge`, `android-navigation-3:navigation-3` (Android-specific work) |
| QA lead | `kmp-skills:kotlin-kmp-code-review`; `kmp-skills:kotlin-testing-kmp` | passes the reviewers' skills in each brief |
| `qa-platform` | `kmp-skills:kotlin-platform-kmp-bridges`; `kotlin-core-skills:kmp-boundaries` | `kmp-skills:kotlin-build-kmp-gradle-governance` (Gradle or target changes); `swiftui-expert:swiftui-expert-skill` (Swift files) |
| `qa-conventions` | | `accessibility-audit-skills:wcag-audit-patterns` (UI diffs); `material-3:material-3` (token checks); `web-design-guidelines:web-design-guidelines` (web) |
| `qa-bughunt`, `qa-correctness` | | `kotlin-core-skills:kotlin-coroutines`, `kotlin-core-skills:kotlin-flows` (concurrency in the diff) |

`kotlin-migrations` is never routed by setup. When an item is one of those migrations, the
Orchestrator proposes installing it in the plan, and the prompt names the one skill the Coder loads.

## Audit (2026-12-14)

Each listed skill folder was scanned with `scripts/audit-skills.sh` and every hit read by hand.

**Approved as pure guidance:** all of `kmp-skills`, `kotlin-core-skills`, `material-3`,
`mobile-design-skills`, `accessibility-audit-skills`, `web-frontend-design`, `android-adaptive`,
`android-edge-to-edge`, `android-navigation-3`. Every hit was read: they are documentation (an
`npm install` line in a web example), domain vocabulary ("single source of truth" as a data-layer
rule, "export-over-render as source of truth" for design transcription), or false matches inside
ordinary words. None is a directive about how the agent should work. No folder contains hooks,
agents, commands, MCP servers, symlinks or invisible Unicode.

**Approved with a note:**
- `swiftui-expert`: ships Python scripts that record and analyse Instruments traces, used only when
  someone asks to profile. Reviewers never run them (they run nothing).
- `web-design-guidelines`: at this commit the rules are bundled and the skill says "Do not fetch
  rules from the network"; the bundled `references/command.md` matches the SHA-256 the skill publishes
  (`d246b026…`). Its only `curl` is in a maintainers' "Updating the Guidelines" section. Earlier
  versions fetched rules at review time, so re-check on every bump.
- `kotlin-migrations`: runs its own phased scripts and uses `git stash` / `git restore` during
  probes. Acceptable only inside an approved migration item, under the Coder's stage. Hence opt-in.

**Excluded by taking skills only:** mmiani's five agents (planner, implementer, reviewer, validator,
fixer) and its orchestration hooks; wshobson's `ui-designer`, `design-system-architect` and
`accessibility-expert` agents and its commands; the Kotlin repo's MCP server.

**Rejected:**
- **Compose Kit** (Meet-Miyani/compose-skill): a competing workflow, not guidance. Its entry skill
  sets its own task flow ("never ask how the architecture should look", "run it and look");
  `compose-project` writes a "Project decisions" section into `CLAUDE.md`/`AGENTS.md` and installs
  guard scripts into the repo; every skill's checklist ends with the kit's `run-checks.sh`; the skills
  cross-reference each other, so none can be taken alone.
- **ui-ux-pro-max** (nextlevelbuilder): its required design-system step writes
  `design-system/<project>/MASTER.md` as the "Global Source of Truth", which would compete with the
  Design System artifact and its mirror. Web-first.
- **android `testing-setup`**: creates or edits `AGENTS.md`.
- Smaller packs (felipechaux, youndie, filippkowalski, ahmetoguzer, naufalprakoso, KodeinKoders):
  too little signal, or a single monolithic file tied to one architecture.

## Bumping a pin

1. Clone the upstream repo at the new commit into a scratch folder outside any project.
2. Run `scripts/audit-skills.sh <each listed skill folder>` and read every hit and every new file.
3. Check the folder the entry points at still contains no `plugin.json`, `agents/`, `commands/`,
   `hooks/` or `.mcp.json` that would load (a `plugin.json` at the path would make the plugin load
   its own component list).
4. Install into a throwaway config (`CLAUDE_CONFIG_DIR=<scratch> claude plugin install …`) and confirm
   with `claude plugin details <entry>@kmpcrew` that only the listed skills load, with 0 agents,
   hooks and MCP servers.
5. Update the `sha` in `marketplace.json`, this file's table and audit date, and the changelog.
