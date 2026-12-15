# Device check

How KMPCrew looks at a built change on real devices, emulators and simulators. The Orchestrator runs
it after the Coder reports (or the user runs `/kmpcrew:device <item>`); the Designer uses the same
recipes to fill gaps for a fidelity review. The Coder never runs it.

The check **reads**: it installs a debug build and drives it, but never edits source. Results go to
`docs/kmpcrew/items/<item>/device-rN.md` (N = one more than the highest existing round) and
screenshots to `docs/screenshots/<item>/<target>/`.

## What to check

Take the list from the plan's **Device check** section and the spec's state table. Always add, for
every UI target the change touches:

- each state the change introduces or alters, reached for real (offline, empty, error, loading);
- dark theme;
- the largest standard font scale (and one accessibility size on iOS);
- the touch-target spacing of anything new, **measured**, not eyeballed: Android from
  `uiautomator dump` bounds ÷ density, iOS from the accessibility frame in points.

Write each check as a row before you run it, so a check you could not do stays visible as
`NOT VERIFIED` instead of disappearing.

## Android (emulator or device)

```bash
adb devices                                   # nothing attached → mark Android "not checked" and say so
emulator -list-avds                           # boot one if the user agrees: emulator -avd <name> &
./gradlew :<app module>:installDebug          # module from profile.md
adb shell am start -n <applicationId>/<launcher activity>
adb exec-out screencap -p > docs/screenshots/<item>/android/<NN>-<what>.png
adb shell uiautomator dump /sdcard/ui.xml && adb pull /sdcard/ui.xml "$TMPDIR/ui.xml"   # bounds in px
adb shell wm density                          # px per dp = density / 160
adb shell cmd uimode night yes                # dark   (reset: night no)
adb shell settings put system font_scale 2.0  # large  (reset: 1.0)
adb shell cmd connectivity airplane-mode enable   # offline (reset: disable)
```

Name every screenshot uniquely (`01-online-list.png`, `02-offline-banner.png`); never reuse one name.

## iOS (simulator, macOS only)

```bash
xcrun simctl list devices available           # pick the device named in profile.md
xcrun simctl boot "<device>" ; open -a Simulator
xcodebuild -project <iosApp>.xcodeproj -scheme <scheme> -configuration Debug \
  -destination 'platform=iOS Simulator,name=<device>' -derivedDataPath build/kmpcrew-ios build
xcrun simctl install booted build/kmpcrew-ios/Build/Products/Debug-iphonesimulator/<App>.app
xcrun simctl launch booted <bundle id>
xcrun simctl io booted screenshot docs/screenshots/<item>/ios/<NN>-<what>.png
xcrun simctl ui booted appearance dark        # reset: light
xcrun simctl ui booted content_size accessibility-extra-large   # reset: large
xcrun simctl status_bar booted override --time 9:41   # optional, stable screenshots (reset: clear)
```

The simulator shares the Mac's network: there is no command to take it offline. Offline behaviour on
iOS is a manual scenario (Network Link Conditioner, or a device in airplane mode) unless the user
does it with you.

## Desktop (JVM), when declared

`./gradlew :<app module>:run`, then capture the window (`screencapture -x -l <window id>` on macOS,
or ask the user for a screenshot). Check keyboard navigation and focus order by hand. Best effort:
say exactly what was and was not checked.

## Web (Wasm/JS), when declared

`./gradlew :<app module>:wasmJsBrowserDevelopmentRun` (or the `js` equivalent), then drive the page
with a browser automation tool if one is available, otherwise ask the user. Check keyboard
operation and visible focus.

## Screen readers: manual only

Injected taps under TalkBack or VoiceOver are unreliable: they activate the wrong element or are
swallowed by the speech overlay. You may confirm labels from the accessibility tree
(`uiautomator dump`, the simulator's accessibility inspector), but announcements, custom actions and
focus order go to the user as manual scenarios. Mark them `NOT VERIFIED` here.

## Reset everything you changed

Dark mode, font scale, content size, airplane mode, status-bar overrides, any TalkBack setting. List
in the report what you restored and anything you could not restore.

## Report: `items/<item>/device-rN.md`

Use `templates/item/device.md` from the plugin root:

- header: item, round, date, who ran it, the build (commit or "working tree at <time>"), devices per target;
- one table per target: `# · Check · Result (PASS / FAIL / NOT VERIFIED) · Evidence (screenshot names, dump)`;
- what was changed on each device and restored;
- what was not covered and why, so QA can turn it into manual scenarios.

A FAIL goes to the Orchestrator for the correction plan, like any other Blocking finding.
