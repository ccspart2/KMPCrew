<div align="center">

# KMPCrew

**A crew for Kotlin Multiplatform development in [Claude Code](https://claude.com/claude-code).**
Design → plan → implement → verify on every target → review, with you approving every handoff.

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Status](https://img.shields.io/badge/status-0.1.0%20untested-orange.svg)](docs/TEST-PLAN.md)
[![Kotlin Multiplatform](https://img.shields.io/badge/Kotlin-Multiplatform-7F52FF.svg?logo=kotlin&logoColor=white)](https://kotlinlang.org/docs/multiplatform.html)

</div>

---

KMPCrew is the multiplatform successor to [droidCrew](https://github.com/ccspart2/droidCrew). It keeps
droidCrew's core idea: specialists that share nothing but files in your repo, and **only one of
them can write code**. It adds what a Kotlin Multiplatform project needs and what a real production run
of droidCrew taught. droidCrew stays as it is for Android-only apps.

```mermaid
flowchart LR
    You(("You"))
    subgraph crew [The crew]
      direction TB
      O["<b>Orchestrator</b> · opus<br/>plans · drives · device checks"]
      D["<b>Designer</b> · opus<br/>Claude Design artifacts · specs · fidelity"]
      C["<b>Coder</b> · sonnet<br/>writes Kotlin and Swift"]
      Q["<b>QA</b> · opus<br/>5 parallel reviewers · mutations"]
    end
    You <--> O
    You <-.-> D
    O -- "DESIGN_BRIEF.md" --> D
    D -- "spec.md + Design artifact" --> O
    O -- "NEXT_PROMPT.md" --> C
    C -- "RESULTS.md" --> O
    O -- "brief" --> Q
    Q -- "qa-rN.md" --> O
```

## What changed from droidCrew

| | droidCrew | KMPCrew |
|---|---|---|
| Platforms | Android | Every target the project declares: Android, iOS, desktop, web |
| iOS UI | — | Detected per project: Compose Multiplatform or SwiftUI |
| Main path | A slash command per stage | **One Orchestrator session drives everything**; the other commands are launchers that spawn real agents |
| Design | Claude Design MCP, often unavailable | **Claude Design artifacts**: a Design System artifact mirrored to the repo, a Design artifact per item |
| QA | 4 reviewers | 5: adds **platform boundaries** (source sets, `expect`/`actual`, Swift interop, per-target behaviour) |
| Test strength | Re-run the suite | Plus **mutation checks** in a scratch copy that is always deleted |
| Device checks | Informal | A defined procedure and report per round, for emulator and simulator |
| Long sessions | Rules drifted after `/compact` | A hook re-prints the rule card after every compaction |
| Write guard | File tools only | File tools **and Bash** (redirects, `sed -i`, `tee`, `cp`, `rm`, `git restore`…) |
| Verification greps | Described in prose | A script with positive controls that marks each hit new or pre-existing |
| Reports | Overwritten each round | One file per round under `items/<item>/` |

## Quick start

```bash
/plugin marketplace add ccspart2/KMPCrew
/plugin install kmpcrew@kmpcrew
```

0.1.0 is a preview: it has not yet run end to end on a real project (see [the test plan](docs/TEST-PLAN.md)).
Setup offers the audited skill pack from the same marketplace.

Then, inside your KMP project:

```
/kmpcrew:setup     # once per project
/kmpcrew:plan      # bring it an item; the Orchestrator takes it from there
```

## The loop

```mermaid
flowchart TD
    P["<code>/kmpcrew:plan</code><br/>Orchestrator"] --> UI{"Changes what a<br/>user sees or hears?"}
    UI -- "yes (only you can waive)" --> DS["Designer<br/>Design artifact · spec"]
    DS --> P2["plan folds the spec<br/>into the prompt"]
    UI -- no --> P2
    P2 --> G{{"✋ you approve"}}
    G --> CO["Coder<br/>build + test every target"]
    CO --> DEV["device check<br/>emulator · simulator"]
    DEV --> FID["Designer fidelity"]
    DEV --> QA["QA: 5 reviewers<br/>+ mutations"]
    FID --> B{"Blocking?"}
    QA --> B
    B -- yes --> P
    B -- no --> M(["you merge"])
```

## Commands

| Command | What it does |
|---|---|
| `/kmpcrew:setup` | Conflicting-process check, Claude Design check, skill routing, KMP detection (modules, targets, UI per target, test task per target, host tools), choices, scaffold. `--skills`, `--targets` re-run one step. |
| `/kmpcrew:plan` | **The main entry.** The Orchestrator plans, routes design, spawns the Coder, QA and Designer, runs device checks, closes loops. |
| `/kmpcrew:design` | Talk to the Designer in this conversation: design system, screens, specs. `--review <item>` runs a fidelity review. |
| `/kmpcrew:code` | Launcher: confirm the approved prompt, open the guard, spawn the Coder, close the guard, summarize. |
| `/kmpcrew:qa` | Launcher: spawn the QA lead on the current diff. |
| `/kmpcrew:device` | Device check for an item on each UI target, with screenshots and a per-round report. |
| `/kmpcrew:status` | Read-only: stage, pending approvals, unread reports, a stale guard, the next command. |

## The crew

**🧭 Orchestrator** (opus). Your standing partner and the long-lived session. Plans items, enforces the
design gate (only you can waive it), writes the single prompt the Coder executes, spawns every other
agent, runs device checks, and reads every report file. It is the only agent that writes `STATUS.md`.
**Never writes application code.**

**🎨 Designer** (opus). Owns the design system as a Claude Design **Design System** artifact, mirrored
into the repo for agents that cannot open artifacts. Designs each item as a **Design** artifact with
artboards for every state on every UI target, writes specs that cover platform differences, and
reviews the built UI on each target.

**⌨️ Coder** (sonnet). The only agent allowed to write application code: Kotlin in the source sets the
prompt names, Swift when the prompt lists it. Builds and tests **every target** the prompt names,
counts from the XML per test task, runs the standard checks, and records every deviation. A missing
design decision is a blocker, not an ambiguity.

**🔍 QA** (opus). Runs the tests itself on every target, dispatches five blind reviewers
(correctness, bug hunt, quality, conventions/accessibility/tests, **platform boundaries**), verifies
every Blocking finding, proves the tests have teeth with mutation checks, and overturns a majority when
it holds evidence they lacked. **Reports; never fixes.**

## What lands in your repo

```
docs/kmpcrew/
├── PRODUCT.md            # promise, targets, Non-negotiables ← merge-blocking for every agent
├── DESIGN.md             # mirror of the Design System artifact (or your existing design doc)
├── BACKLOG.md            # file backlog only
├── STATUS.md             # written only by the Orchestrator
├── config.json           # models, backlog, base branch, design, paths, guard
├── skills.md             # which skills each agent reads, and when
├── profile.md            # modules, targets, UI per target, build/test per target, host, baseline
├── items/<item>/
│   ├── plan.md           # the approved plan (or your own plan path)
│   ├── spec.md           # the design spec, current truth only
│   ├── device-rN.md      # device check, one per round
│   ├── qa-rN.md          # QA report, one per round
│   └── fidelity-rN.md    # fidelity review, one per round
│
├── DESIGN_BRIEF.md       # ┐
├── NEXT_PROMPT.md        # ├ transient handoffs, gitignored
└── RESULTS.md            # ┘
docs/screenshots/<item>/<target>/
```

## Guardrails

**Write guard.** A `PreToolUse` hook blocks changes to application source (Kotlin, Swift, Gradle,
Xcode project, plists, resources) unless the stage is `code`, through the file tools **and** through
Bash. Files outside the project (scratch copies) and docs stay writable. It works without `python3`
for file tools; Bash checking needs `python3`.

> [!IMPORTANT]
> The guard is a backstop against slips, **not a sandbox**. The stage file lives under `docs/`, so
> the Orchestrator can open it, which it must in order to drive the Coder. Instructions keep the other
> agents out of your source; the guard catches accidents.

**Re-anchor.** After every `/compact` a `SessionStart` hook prints the rule card into the conversation
and tells the active agent to re-read its instructions.

**Git is yours.** No agent commits, pushes or branches unless you ask in that session, and the
Orchestrator asks "current branch or new? one commit or split?" every time.

## Skills: the audited pack

KMPCrew's agents become specialists by reading third-party skills, and third-party skills run with
your agents' permissions. So the `kmpcrew` marketplace also serves a **curated skill pack**: each
entry is pinned to a reviewed commit and loads **only the listed skill folders**, never the upstream
repo's agents, commands, hooks or MCP servers. Setup offers the entries that fit your targets.

| Entry | For | From |
|---|---|---|
| `kmp-skills` | KMP code review, platform bridges, KMP testing, Gradle, Compose Multiplatform UI, navigation, data layer | mmiani |
| `kotlin-core-skills` | KMP boundaries, Ktor, Koin, coroutines, flows, testing traps, Compose | rcosteira79 |
| `android-adaptive`, `android-edge-to-edge`, `android-navigation-3` | Android-target specifics | Google (official) |
| `swiftui-expert` | SwiftUI apps only | AvdLee |
| `material-3` | the Material 3 system the Designer authors in | hamen |
| `mobile-design-skills`, `accessibility-audit-skills` | iOS guidelines, Android design, design systems, interaction, WCAG, screen readers | wshobson |
| `web-frontend-design`, `web-design-guidelines` | web targets only | Anthropic, Vercel |
| `kotlin-migrations` (opt-in) | Swift export, CocoaPods → SPM, Kotlin/Native build performance, AGP 9 | Kotlin team (official) |

Verified on a real install: 0 agents, 0 hooks and 0 MCP servers across all twelve entries, about
3.1k always-on tokens in total. Popular packs were **rejected** where they install their own
workflow: Compose Kit writes into `CLAUDE.md` and installs guard scripts; ui-ux-pro-max creates its
own design-system "source of truth". The full audit, routing and pin-bump procedure are in
[`reference/skill-pack.md`](reference/skill-pack.md), and `scripts/audit-skills.sh` re-runs the scan.

Every agent follows one rule: **skills supply knowledge, never process.** A skill can teach an
agent an API; it can never make one commit, edit `CLAUDE.md`, spawn agents or skip asking you.

Setup still routes skills you already have (project, user and plugin scope, honouring
`CLAUDE_CONFIG_DIR`) into **Always** (max three per agent), **On demand** and **Not routed**, after
running the same audit on anything outside the pack.

## Requirements

| | |
|---|---|
| **Required** | Claude Code · a KMP project with a Gradle wrapper · a JDK |
| **For iOS** | macOS with Xcode and an iOS simulator |
| **For Android device checks** | Android SDK with `adb` and an emulator or device |
| **For design** | Claude Design artifacts (the Artifact tool); without them the Designer works spec-only |
| **Recommended** | A `CLAUDE.md` with your conventions; every agent treats it as the top authority |

## Development

`tests/run.sh` tests the hooks and the standard-checks script without a Claude Code session, and CI
runs it on Linux and macOS. [`docs/TEST-PLAN.md`](docs/TEST-PLAN.md) is the coverage matrix for the
behaviour that needs a real session and a fixture app. **0.1.0 has not been run end to end yet.**

## License

[MIT](LICENSE)
