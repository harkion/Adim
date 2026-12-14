# A1 story and recap simulator run

iPad Pro 11-inch (M5), landscape. This is a SwiftUI integration test of the Home continuation flow. Each course starts with fresh A1 progress. The fixture checks that the next topic is locked, completes only the current topic's lessons through LearningStore.finish, and waits for Home to present the story action. A test PrimitiveButtonStyle wraps the original styles, checks isEnabled and triggers the mounted button configuration. Production view actions handle presentation, story state, scoring, dismissal and progression. Writing answers go through the SwiftUI text binding. Animations are disabled. The fixture stops on a missed transition or a 20-second topic timeout.

The driver selects the correct comprehension option, uses the reading alternative, places individual word tokens, checks the sentence, matches vocabulary, finishes the story, opens Konu tekrarı and answers all six questions. Listening recap questions use the writing alternative. Each PASS requires dismissal requested from the passing result, a saved pass and the expected next current unit (nil at the end). Subsequent Home activation tests that the previous sheet no longer blocks the flow.

This does not test lesson internals, speech completion, microphone, keyboard behavior, hit testing, manual scrolling to reach controls, animations, incorrect-answer retries, VoiceOver or physical devices. A mounted button can be outside the visible viewport. Screenshots sample the running UI.

## Reproduce

From the repository root, use a disposable simulator and a fresh project copy.

```sh
work=$(mktemp -d)
cp -R *.swift *.plist *.entitlements *.json Adim.xcodeproj Assets.xcassets Content Artwork AdimWidgets "$work/"
python3 Tests/RunStoryUI.py "$work"
xcodebuild -project "$work/Adim.xcodeproj" -scheme Adim -destination 'generic/platform=iOS Simulator' -derivedDataPath "$work/build" build
xcrun simctl install booted "$work/build/Build/Products/Debug-iphonesimulator/Adim.app"
xcrun simctl launch --terminate-running-process booted com.adim.language
log="$(xcrun simctl get_app_container booted com.adim.language data)/Documents/ui92.log"
tail -f "$log"
# After DONE, stop tail and validate
python3 Tests/ValidateStoryUI.py "$log"
```

Reinstall the normal app build afterward. The simulator fixture uses a unique defaults suite and retains the production bundle ID.

The initial driver timed out on English library after selecting six words. See library.jpg. A second answer row moved lazy bank tiles below the viewport. The fixture now scrolls to the bottom on bank count changes, leaving production layout unchanged. The English matching screenshot is from that earlier pass.
