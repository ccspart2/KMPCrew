# Project profile

Detected by `/kmpcrew:setup` on YYYY-MM-DD. The codebase always wins over this file; when they drift, fix this file.

## Modules
| Module | Kind (KMP library / app / Android app / iOS app) | Targets | Notes |
|---|---|---|---|

## Targets
| Target | UI | Build | Test (forced to run) | XML results | Device check |
|---|---|---|---|---|---|
| android | Compose Multiplatform | `./gradlew :composeApp:assembleDebug` | `./gradlew :composeApp:testDebugUnitTest --rerun` | `composeApp/build/test-results/testDebugUnitTest/` | emulator `<avd>` |
| ios | Compose Multiplatform / SwiftUI | `xcodebuild -project iosApp/iosApp.xcodeproj -scheme iosApp -destination 'platform=iOS Simulator,name=<device>' build` | `./gradlew :shared:iosSimulatorArm64Test --rerun` | `shared/build/test-results/iosSimulatorArm64Test/` | simulator `<device>` |
| jvm (desktop) | | `./gradlew :composeApp:jvmJar` | `./gradlew :composeApp:jvmTest --rerun` | `composeApp/build/test-results/jvmTest/` | `./gradlew :composeApp:run` |
| wasmJs (web) | | | `./gradlew :composeApp:wasmJsBrowserTest --rerun` | | |

Delete the rows the project does not declare. The commands above are examples; record the real ones.

## Stack
| | |
|---|---|
| Kotlin / AGP / Compose Multiplatform | |
| iOS integration | framework name · static/dynamic · SPM / CocoaPods / direct · SKIE / KMP-NativeCoroutines / Swift export / none |
| DI | |
| Navigation | |
| Persistence | |
| Networking | |
| Resources | Compose Multiplatform `Res` / Android `R` / iOS `Localizable` |
| Test stack | kotlin-test, kotlinx-coroutines-test, fakes (no mocks) |
| Theme locations | Compose: `…/theme/` · Swift: `…` (the only places raw colour and dimension values may live) |
| Standard checks | `<plugin root>/scripts/standard-checks.sh --base <base> --theme /theme/` |

## Host
| Tool | Version / state |
|---|---|
| OS | |
| JDK | |
| Xcode | |
| Simulators | |
| Android SDK / emulators | |
| adb | |

## Test baseline
| Target | Tests | Date | Verified by |
|---|---|---|---|
| android | unverified | | |
| ios | unverified | | |

## Conventions observed in the repo
- 
