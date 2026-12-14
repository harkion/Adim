# A1 interface review · 14 December 2026

iPad Pro 11-inch M5 simulator. TapAudit used the audit bundle and a separate copy of the app. Three XCUITests passed in the clean run. Run python3 Tests/PrepareTapAudit.py with a fresh directory path, then run the TapAudit scheme on an iPad simulator with parallel testing disabled. Run python3 Tests/StoryTranslations.py from the project root for content coverage.

| Screen | Observations and checks |
|---|---|
| Öğren | Current lesson action opens the first exercise. Lesson choices have text and selection marks. Continue is disabled before answering. |
| Öğretmenim | Offline status, example, audio and input are visible. Keyboard and live conversation untested. |
| Kartlar | Started and left a matching round. A long Turkish clue was cut off in cards.jpg. Changed the one-line rule to allow wrapping and flexible height. |
| Hikâyeler | Opened Dutch introductions in portrait and English library in landscape. Revealed Turkish, hid it in Dutch, passed comprehension, built the English sentence using the reading alternative, moved a word and restored it, submitted and revealed the completed line. Selected tokens and bank both fit. Check button near lower edge may still require scrolling. |
| Gelişimim | Garden and week start visible. Tab bar overlays the lower scrolling area. Check last row reachability at large text sizes. |
| Ayarlar | Language, reminders and accessibility visible. No user preferences or permissions changed. |

The supplied screenshots show the clean run before the card wrap fix. Portrait tab views and two story routes are a sample. No claims about every sheet, Dynamic Type, VoiceOver, hardware taps, microphone or playback. The separate story-ui trace predates this change. A repeated test initially failed with retained story progress. The test generator now clears only the dedicated audit domain. Production saves are unaffected.
The tab and matching smoke test passed again after the wrap change. See cards-after.jpg for the new random round.
