# Challenge practice verification — 23 October 2026

Scope: optional completed-lesson challenges and actionable local practice guidance. This is not a full release, security or CEFR curriculum audit.

## Implementation and evidence

- Existing history rules verified: difficulty means at least three incorrect results in the last five separate sessions; strength requires three consecutive correct, independent results. History deduplicates each evidence item within a session and retains at most 20 attempts. Language is part of each evidence identity.
- Challenge state keeps one session across questions and retries. Help is unavailable before an attempt. Only the first submission per phrase/skill enters history; a corrected answer does not erase the original error. Writing and listening evidence do not create individual-word mastery or speaking credit.
- Store persistence test uses an isolated UserDefaults suite and compares encoded progress before/after practice. Completion, days and skill sets remain unchanged; history survives store recreation. The host WidgetKit call emits sandbox warnings; the test assertions pass. No production progress defaults were edited for this test.
- Core/challenge executable passed, including Ece speech normalization and existing history regressions. Streak executable passed. Python unittest discovery passed all 19 server tests. `git diff --check` passed.
- Full Debug iOS Simulator build succeeded with Xcode 27 / Swift 6.4 (project Swift 5 mode, deployment iOS 17), scheme Adim, signing disabled, derived data `/tmp/adim-challenge-build`. This was an app build, not syntax parsing.
- iPad Pro 11-inch (M5), iOS 27 Simulator: completed the existing Arkadaşlarımız guided lesson; opened its challenge; entered an incorrect answer, revealed help, corrected it; submitted Ece with Return; completed all six questions including the three listen/write prompts. Summary correctly showed five independent first-attempt successes. Returning home retained Tamamlandı and one completed lesson.
- Two additional deliberately unsuccessful challenge rounds plus the first produced a recurring writing suggestion. Gelişimim showed three difficulties in four sessions (including the original guided lesson). Its Arkadaşlarımız link opened that lesson's introduction. Empty-history guidance was also checked earlier in this simulator session.
- Audio controls were operated, but audible playback quality and physical microphone recognition were not assessed. Ece speech still requires the real-device checklist.

## Focused readiness review

| ID / Check | Applicability and reason | Status | Priority | Evidence | Next action |
| --- | --- | --- | --- | --- | --- |
| W01 / destinations | Guidance references existing learning content | Pass | — | Resolver tests reject stale/mismatched language destinations; simulator opens intended lesson | None |
| W09 / control names | Native accessible controls | Pass | — | Semantic snapshot exposes named close, answer, help, submit and lesson-link controls | VoiceOver listening remains below |
| W10 / layout and input | Native iPad challenge | Needs verification | P2 | Default-size iPad screenshot and Enter submission checked; semantic fonts, wrapping and scroll layout inspected | Test larger text, VoiceOver and narrow iPhone width |
| W13 / answer feedback | Retry and optional help | Pass | — | Incorrect answer stays editable; help then correction tested; automated empty/double submission checks | None |
| W14 / completion | Optional challenge must preserve normal completion | Pass | — | Store persistence assertions and simulator completed badge/count after finishing and dismissing rounds | None |
| L08 / additional storage | Existing practice history only | Pass | — | Same bounded history schema; no new storage system or raw typed answer persisted | No broader retention review performed |
| L10–L11 / changed data flow | Local performance data | Pass | — | Focused source inspection: no new credentials, recordings, transcript persistence, analytics, service or API calls; uses existing TTS | Not a network-capture/security certification |

Other checklist areas are **Not assessed—outside scope**. No new dependencies or artwork were added. Existing Ece edits, internal IDs and saved-progress schema were preserved. No full legal, privacy-policy, distribution or provider review was performed.

## Short iPad checklist

1. Turn on “Tamamladığım dersleri de göster”; open “Kendini dene” on a completed lesson. Close halfway and verify it remains completed.
2. Make a mistake, reveal help, correct it and finish. That question must not count among independent first-attempt successes.
3. Try the listening prompts and Enter with your keyboard; repeat in English and confirm Dutch guidance stays separate.
4. Use larger text and VoiceOver; ensure answer, help, next and close remain readable/reachable.
5. Recheck Ece in English/Dutch speaking exercises on the real iPad. The new challenge itself does not record speech.
