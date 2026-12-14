# Session 2 · 14 December 2026

iPad Pro 11-inch M5 simulator. The canonical Adim app built and launched after testing. No physical microphone, cloud recognition, background telephone interruption or human pronunciation evaluation is implied.

## Progression

The fresh SwiftUI event trace covers 46 topics per language, 368 pairs and 552 ordered recap advances. Both final topics closed their course. Run `python3 Tests/ValidateStoryUI.py Audits/session2/events.txt`. See ../story-ui/README.md for the driver. This run used seeded lesson completions, mounted control triggers, text bindings and audio alternatives. It predates the final permission-specific lesson change.

## Touch tests

Run `python3 Tests/PrepareSessionTwo.py /tmp/new-adim-audit` from the repository root with a fresh destination. Run scheme TapAudit there with parallel testing disabled. Use a disposable simulator. Only that copy exposes answer identifiers and a one-step speaking scenario. It resets the audit defaults domain on launch. The main test run passed four cases (tabs, Dutch, English and recap). The microphone case initially missed a Settings row off screen. After adding scrolling it passed separately, then passed again with the speaking fallback assertion.

- wrong.png and reorder.png cover wrong comprehension, reopening at the same question, correction, submitting the wrong sentence order and fixing it.
- four.png and pass.png cover two assisted answers, 4/6, retry from question one, passing, returning and opening the next lesson. First-topic lessons and story were seeded. The test uses writing substitutions and types through XCTest.
- denied.png and fallback.png cover denying microphone access, no second permission prompt and reaching the writing field from the first blocked speaking attempt.

## Audio and automated suites

Launch the generated Adim scheme with `-onboarded YES --audio-check --adim-audio-probe`. Documents/audio-check.txt captures completion callbacks, stop and rapid replacement. Library/Caches/AudioProbe contains the separate offline AVSpeechSynthesizer renders. WAV files were converted with afconvert. Karen and Ellen were selected by the simulator. The tea sentence was 3.235 vs 4.113 seconds in English and 3.884 vs 4.936 in Dutch. The rate multiplier is not a duration ratio. Stopping was tested explicitly, not a system-generated cancellation midway through a multi-part prompt.

Core, challenge store, progression, redesign store, streak, sentence assembly, reconstruction store, garden, garden store, character rename, translation coverage and 19 server tests passed. Use a writable Swift module cache as in README.md.

## Real iPad follow-up

1. Compare both speeds in each language with the actual installed voices. Switch speed mid-sentence and background the app. Check that interrupted audio cannot earn listening credit.
2. With permission granted, speak a sentence containing Katya or John in each course. Check partial and final results, silence, retry, and headphones.
3. Check speech recognition denied separately from microphone denied. Verify writing remains available without speaking credit. Repeat offline.
