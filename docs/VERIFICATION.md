# Adım verification guide

Run commands from the Git root containing Adim.xcodeproj. Use a disposable simulator for fixtures. Confirm the selected build and data domain before launch. Restore the normal build afterward.

## Local checks

With Xcode, Swift and Python 3 installed on macOS, run `./Tests/check.sh`. The script stops on failure and isolates its Swift build products and module cache. It covers curriculum, progression, translations, sentence construction, stores, streaks, garden, character continuity and server tests. It does not launch the app.

## Choose checks by risk

| Changed area | Exercise | Expected result |
|---|---|---|
| A1 content | Follow a new word from its lesson to matching, dialogue, Turkish reveal and review in both courses. Inspect long words, repeated tokens, contractions and distractors. | Natural dialogue, unambiguous answers, correct order, stable token identity and no hidden answer spoken by a meaning tile. |
| Stories | Answer incorrectly, close and reopen, correct it, reorder a wrong sentence and finish matching. Reread and replay. | The saved step and first attempt survive. Help stays recorded. No duplicate daily reward. |
| Gates | Try opening the recap early. After the story, submit twice, earn 4/6, retry for 5/6 and reopen after relaunch. Check the last topic. | No early unlock, repeated question one or skipped question. Exactly six advances. Passing opens the next topic once. Completed status uses a label or symbol as well as color. |
| Audio | Replay, switch speeds rapidly, interrupt playback, try missing audio and deny microphone and speech permissions separately. | No overlap or premature credit. Retry and non-audio alternatives remain reachable. Check the evidence type after substitution. |
| Layout | Tap through the affected flow on iPad in both orientations. Try large text, keyboard, VoiceOver and Reduce Motion. Use Küçük okur for long answers. | Readable clues, reachable bank and submit action, no bottom-bar obstruction, 44 pt touch targets and a tap alternative to dragging. |
| Persistence | Load an older save, change languages, repeat today, relaunch and cross midnight, DST and challenge boundaries. Compare widget and app. | No relocking started topics, cross-course evidence, duplicate rewards, lost plants or invented dates. Check both widget sizes and App Group membership. |

## Simulator evidence

1. **Tap tests.** Use the commands below. The generator creates its destination. Run the generated TapAudit scheme with parallel testing disabled. Only this copy exposes test answers, seeds selected flows and clears the audit defaults domain. See [the retry and audio report](../Audits/session2/README.md) for launch arguments, screenshots and hardware checks.
2. **All routes.** For progression, story structure or curriculum changes and before release, repeat the [story driver procedure](../Audits/story-ui/README.md) on an isolated simulator. Validate the newly generated log with `python3 Tests/ValidateStoryUI.py "$log"`. Compare its ordered IDs with the intended course list. The driver seeds lesson completions and activates mounted SwiftUI controls. Use tap tests separately for scrolling, keyboard input and touch reachability.
3. **Hardware.** Verify actual recognition, pronunciation, interruptions, headphones and offline behavior on a real iPad. Record what remains untested if unavailable.

```sh
audit="$(mktemp -d)/AdimAudit"
python3 Tests/PrepareSessionTwo.py "$audit"
open "$audit/Adim.xcodeproj"
```

The [expanded A1 curriculum](A1_DEPTH.md) has 46 topics and 353 lessons per course. Tests/A1Topics.txt pins the pre-expansion topic order. When intentionally expanding it, review Tests/ProgressionTests.swift, Tests/StoryTranslations.py, Tests/StoryUI.swift.fixture and Tests/ValidateStoryUI.py together. Update the expected IDs and counts from the planned curriculum. Keep assertions that catch missing, reordered or duplicate topics. Check generator source substitutions after SwiftUI refactors.

For each run, record the build, simulator or device, language, steps, result and unresolved risks. Save representative screenshots for UI changes, short recordings for motion and measured durations with samples for pacing. Keep personal data and secrets out of evidence.
