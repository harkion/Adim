# A1 story audio · 15 December 2026

The original 24 [pilot](../story-pilot/README.md) recordings remain unchanged. The additional 528 WAVs total 41,200,558 bytes before packaging. The app includes 276 clips per course. One line per story is a hidden listening prompt. The other 460 clips are dialogue. The 90 guest lines use F5 or M3. See [cast choices](../../CHARACTER_GUIDE.md) and [maintenance](../../docs/STORY_MEDIA.md).

## Generation and review

Local Supertonic 3 using the pilot model revision, NumPy 2.5.5 and ONNX Runtime 1.32.0. No learner recordings or cloud synthesis. The new batch used ten steps, language tags en or nl, straight apostrophes, NFKD text, speed 0.94 and seed 3100 plus the zero-based export row. Audio was downsampled to 22,050 Hz mono PCM16, trimmed and padded. See sha256.txt for the exact shipped files.

A local recognizer screened concatenated audio for each story. Five alternate takes used speed 0.84 and seed 5310 plus row number. They were en-sentences-0, nl-booking-2, nl-haircut-3, nl-housing-7 and nl-rail-5. The English opening “Tea or coffee, Katya?” was recognized individually but still omitted in the continuous transcription. Dutch recognition also confused some words, including thee and de. Human listening review remains important, especially for short lines and regional pronunciation.

## Simulator evidence

Both Xcode projects built for the simulator. The disposable playback fixture used the final assets. It checked the script and prepared all 552 audio players. In playback.txt the columns are asset, slow mode, successful bundled completion and elapsed seconds. All 39 normal and six slow plays completed, including the five replacement lines. Slow completion took 14–19% longer on paired samples. The fixture also exercised cancellation and Apple fallback. Elapsed time includes setup and callback polling.

To reproduce, use a separate simulator project copy with isolated bundle and group identifiers. Append Tests/PilotAudio.swift.fixture to SpeechService.swift in that copy and replace the reminder restore task with a call to await SpeechService.auditPilot(). Launch and collect Documents/pilot.log through DONE. Never put this hook in the shipping app.

For the route check, prepare another isolated copy with Tests/RunStoryUI.py followed by Tests/PreparePilotUI.py pointing at that copy with --all. Launch and collect Documents/ui92.log. Run python3 Tests/ValidateStoryUI.py Audits/story-narration/routes.txt --listening on the saved trace. The driver seeds lesson completion, activates mounted controls, waits for hidden audio completion, orders words, matches vocabulary and advances the recap with writing alternatives for its listening items. The route run began before the five retakes. These checks do not cover XCUITest touches, audible quality or physical iPad latency.

The recorded run passed all 92 routes, 552 recap advances and both course endings. Tests/check.sh also passed, including the export, hash and PCM checks.
