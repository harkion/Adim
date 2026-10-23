# Optional challenge and actionable guidance — 23 October 2026

Approved scope: the user's in-chat bounded design and 23 October implementation request.
Native inline execution; keep existing Ece changes, IDs, artwork and progress.
iOS 17 deployment / Swift 5 language mode, installed Swift 6.4 toolchain.

- [x] Inspect existing history, lesson routing, Git and instructions.
- [x] Add behavior tests for one round/session, first attempts, help, retries, dictation and language-safe destinations. Observed missing model/API failures before implementation.
- [x] Add the value-type challenge state and resolve recurring-difficulty recommendations against current content.
- [x] Connect completed lessons, challenge UI and existing history; keep completion/skill persistence separate.
- [x] Verify store persistence, Swift/server checks and full simulator build; exercise challenge and guidance UI. Larger-text/VoiceOver runtime checks remain on the device checklist.
- [x] Review changed flows for privacy and release-readiness; document device-only checks in CHALLENGE_VERIFICATION.md.

Review focus: empty lessons/history, stale suggestions, repeated submits, paused/dismissed rounds, larger text and keyboard.
Ruling: no new storage or provider. Challenge dictation records listening evidence; recall records writing evidence. Neither credits individual words or speaking mastery.
Ruling: each phrase is first recalled in writing, then used in a listening-to-writing exercise. Replays of the audio prompt are allowed; revealing the written answer is help.
