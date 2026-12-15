---
name: device
description: Run KMPCrew's device check for an item — install the debug build on an Android emulator or device and the iOS simulator (and desktop/web when declared), check the plan's list plus dark theme and the largest font scale, capture screenshots, reset everything, and write docs/kmpcrew/items/<item>/device-rN.md.
disable-model-invocation: true
argument-hint: "<item id> [android|ios|desktop|web]"
allowed-tools: Read, Write, Bash, Grep, Glob, AskUserQuestion
---

# /kmpcrew:device

If `docs/kmpcrew/` does not exist, stop and point to `/kmpcrew:setup`.

Read `${CLAUDE_PLUGIN_ROOT}/reference/device-check.md` in full and follow it. You read and drive the
app; you never edit source, and you do not change `.stage`.

1. Item from `$ARGUMENTS`, else `STATUS.md`'s current item. Targets: the ones named in `$ARGUMENTS`,
   else every UI target in `profile.md` that the item touches.
2. Build the check list from the item's plan (Device check) and spec (States), plus dark theme and
   the largest font scale per target. Show it before you start.
3. For each target, confirm a device or simulator is available; if not, mark the target "not checked"
   and say why. Ask before booting an emulator or simulator.
4. Run the checks, capture uniquely named screenshots into `docs/screenshots/<item>/<target>/`,
   measure touch targets, and reset everything you changed.
5. Write `docs/kmpcrew/items/<item>/device-rN.md` from `${CLAUDE_PLUGIN_ROOT}/templates/item/device.md`
   (N = one more than the highest existing round). Present the table in chat, list what needs a
   person (screen readers, iOS offline) as manual scenarios, and point back to `/kmpcrew:plan`.
