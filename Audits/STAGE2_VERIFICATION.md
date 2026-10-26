# Stage 2 — audio and sentence reconstruction (25 October 2026)

## Audio
- Both matching handlers now speak visible target-word tiles, including a tile that completes a match. Meaning/image tiles do not pronounce hidden target answers. Existing explicit study controls remain available.
- Speech replaces earlier speech. Matching feedback avoids interrupting an active pronunciation.
- Shared slow multiplier changed from 0.75 to 0.40. Apple utterance rate is not a linear duration multiplier.
- Simulator synthesis at default rate 0.42: English Karen 3.235s normal / 3.524s old slow / 4.113s new slow; Dutch Ellen 3.884s / 4.232s / 4.936s. The new samples are approximately 27% longer, compared with 9% before.
- Samples and duration results: `audio-stage2/`. These demonstrate generated duration, not a human listening review or physical-iPad verification. Installed voices and selected speech speed may affect results.
- Developer fixture `Tests/DeviceSpeechProbe.swift.fixture` generated these public sample sentences with AVSpeechSynthesizer.write. It is not in the app target. To reproduce temporarily append it to SpeechService.swift, invoke startIfRequested from the app task, build with SWIFT_ACTIVE_COMPILATION_CONDITIONS=DEBUG and launch --adim-audio-probe. Remove the temporary hook afterwards. No recordings or personal text are used.

## Sentence reconstruction
- Optional full-screen practice on completed lessons; existing phrases only. Tapping adds/removes tokens; visible reorder buttons, VoiceOver actions and drag/drop supplement tapping.
- Ordered scoring, unique repeated-word IDs, contraction/punctuation handling, transcript assistance, non-audio reading alternative. Replaying audio alone is not assistance; completion callback, not request, gates unassisted submission.
- Evidence uses dedicated listeningWordBank / readingWordBank formats, with no writing-skill or individual-word mastery credit. Only the first attempt is recorded; store-level guard prevents help on retry becoming a second evidence item.
- Automated SentenceAssemblyTests and ReconstructionStoreTests passed: order, duplicate identities, audio gate, help, retry/session deduplication, Codable restoration, language isolation and unchanged progress.
- Actual canonical simulator build succeeded with no warnings/errors (build_run_sim_2026-10-25T14-15-34-362Z_pid19632_94e43a05.log). Earlier simulator interaction confirmed hidden transcript, word selection and playback-completion gate. A small-sheet layout found during inspection was replaced with full-screen presentation.
- Still pending: full-screen visual inspection in both orientations/larger text, drag interaction, VoiceOver traversal, audible real-iPad pacing/cancellation and physical speech regression checks. Simulator UI bridge became unresponsive after reinstall; do not interpret successful tap-tool responses as successful navigation.

## Project compatibility
- Canonical project contains both new files. Outer project's additions are preserved separately in `docs/outer-project-sentence-assembly.patch`; apply from the outer directory after the redesign repair. Reverse-apply check passed against the current outer project.

Outer project app/widget build also passed on 25 October after the sentence source additions.

## Follow-up runtime regression
Simulator interaction reproduced a reset on submitting an answer: publishing history recreated the presented exercise. Isolating the history callback confirmed the trigger. The presenting topic now owns an observable practice session; selection, position, assistance and submitted feedback survive presentation refreshes. No hosting-controller workaround is retained.

Canonical build/run passed without warnings/errors (build_run_sim_2026-10-25T19-22-13-511Z_pid34690_3d5bec18.log). With history recording restored, simulator checks passed for reading fallback submission, advancement to phrase 2, audio-completion gating, incorrect order, visible reorder arrows, and successful assisted retry. Portrait feedback screenshot: screenshots-stage2/retry-feedback-portrait.jpg. SentenceAssemblyTests and ReconstructionStoreTests passed again, including feedback restoration. Landscape, larger text, drag gestures and actual VoiceOver traversal remain pending.
