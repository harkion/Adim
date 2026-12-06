# Adim redesign verification — 24 October 2026

Scope: native Home/path, lesson, recap, completion, listening, motivation and Settings changes. Baseline 60b295d; Swift 5 language mode, iOS 17 deployment target, Xcode 27; iPad Pro 11-inch (M5), iPadOS 27 simulator. Version 0.2.0 / build 2. No release distribution performed.

## Automated evidence

Dependency-free Swift executables compiled and passed:
- Core/ChallengeChecks: existing curriculum/normalization/Ece speech segments and hints, challenge hints/retries/session identity, history recurring difficulty, language separation and guidance destinations.
- ChallengeStoreTests: challenge completion/skills unchanged; persistence, independent evidence and session deduplication.
- ProgressionTests: every lesson exactly once, explicit A1 topic membership, started-topic preservation, English/Dutch isolation, 5/6 pass, 4/6 fail, help exclusion, double submission, retry session identity, empty history and Codable round-trip.
- RedesignStoreTests: migration does not rewrite original progress bytes; duplicate lesson days, duplicate recap awards/dates, relaunch persistence; helped answer retained as assisted, audio replacement stored as writing, same-session retry cannot upgrade the recorded first attempt.
- StreakTests: today/yesterday/lapse/gaps, DST, midnight, timezone date keys, same-date deduplication and empty history.

Actual app build/run succeeded on 24 October with zero compiler warnings/errors. Built Info.plist reports 0.2.0 and 2. Syntax parsing is not used as build evidence. No changes were made to backend services; server integration was not retested in this scope.

## Simulator observations

- Home portrait: compact dashboard, next lesson and current topic visible; existing saved Dutch completion retained and English completion separate.
- Full English A2 lesson: reading selections, explicit listening-to-reading alternatives, typed answers, Return submission, deferred speaking replaced by writing, completion and next recap entry.
- Completion: lesson title, substituted activity wording, daily goal, two-day streak, one combined orchid/first-lesson reward, optional extra practice collapsed.
- Relaunch: completion retained, reward not replayed, next topic still locked before recap.
- Recap: normal-speed audio finishes before submission becomes available, transcript hidden; explicit help and writing replacement exercised. A 5/6 result with one helped answer passed and unlocked the next topic; the following topic remained locked.
- Final landscape Home and lesson screenshots include the safe-area footer. Maximum simulator text size was checked with accessible scrolling; Reduce Motion was enabled during that check, then restored. The older feedback-landscape.jpg predates the footer refinement and is not final layout evidence.
- Settings displayed bundle version 0.2.0 / build 2 and Turkish release notes. The animation preference persisted across relaunch and was restored afterward. Other existing settings were preserved by source inspection, not exhaustively exercised.
- Progress showed earned/locked achievements, Turkish earned dates and sensible guidance with limited history.
- Software-keyboard presentation, spoken VoiceOver output and a flower-stage milestone animation were not directly verified; hardware Return submission was exercised.

## Focused launch-readiness coverage

| ID / Check | Applicability and reason | Status | Priority | Evidence | Next action |
|---|---|---|---|---|---|
| W02 Primary action | Learning-first home | Pass | — | Portrait runtime screenshot; Devam et and topic visible | Check preferred text size on real iPad |
| W09 Accessible names | Native controls and meaningful orchid | Needs verification | P2 | Semantic snapshots expose close/help, states and orchid stage; no spoken VoiceOver walkthrough yet | Real-device VoiceOver navigation |
| W10 Adaptive layout | iPad orientations, text, keyboard | Needs verification | P2 | Portrait/landscape, maximum text size and hardware Return exercised | Real iPad software keyboard and preferred text size |
| W11 Fixed action | Safe-area lesson action | Pass | — | Native safeAreaInset; portrait primary action above home indicator | Verify software keyboard landscape |
| W12 Async/failure | Speech playback and assistance | Needs verification | P2 | Playback-completion gating and explicit fallback; no live microphone interruptions tested | Real-device interruption/no-voice checks |
| W13 Feedback and scoring | Answers, help, retries | Pass | — | Automated first-attempt/history tests and visible correct feedback | Device wording/usability check |
| W14 Completion | Calm combined reward | Pass | — | Full lesson completion and relaunch observed | Verify orchid milestone animation on device |
| Additional: migration | Preserve earned work | Pass | — | Isolated UserDefaults tests, actual installed data survives rebuild | Check personal iPad progress before/after update |
| Additional: Settings/version | Existing controls and actual metadata | Needs verification | P2 | Runtime and built bundle both 0.2.0/2; notes checked; animation preference persisted | Exercise remaining preferences on device |

Other checklist areas: Not assessed—outside this focused native-flow review. No full release, privacy, legal, security, performance or accessibility certification.

## Remaining real-device checks

- Speak sentences containing Ece, Filiz and Eren in both courses; check live highlights, final grading, microphone denial and interrupted recording.
- Listen at normal/slow speed; interrupt audio; verify a reading/writing substitute never becomes listening/speaking evidence.
- Use portrait/landscape, the preferred larger text size, software/hardware keyboards, VoiceOver and Reduce Motion.
- Confirm existing completed lessons/started topics remain accessible, later topics follow recap gates, and optional Kendini dene still preserves normal completion.
- Repeat a lesson on the same day and relaunch: no duplicate day, award or celebration. Return on another day and inspect weekly activity and orchid progress.

A short recap, flower stage or achievement does not establish CEFR mastery. Broader A1 auditing, advanced curriculum expansion, TTS provider changes, additional flowers and any new Home Screen widget remain separate backlog work.

## Screenshot evidence

These are actual simulator captures, not mockups:
- [Home portrait](RedesignScreenshots/home-portrait.jpg) and [Home landscape](RedesignScreenshots/home-landscape.jpg).
- [Lesson landscape](RedesignScreenshots/lesson-landscape.jpg) and [maximum text size](RedesignScreenshots/lesson-large-text-landscape.jpg).
- [Completion](RedesignScreenshots/completion-portrait.jpg) and [5/6 recap result](RedesignScreenshots/recap-pass-portrait.jpg).
- [Settings](RedesignScreenshots/settings-portrait.jpg), [version/build](RedesignScreenshots/settings-version-portrait.jpg), and [achievements/guidance](RedesignScreenshots/progress-landscape.jpg).

Before comparison: the user's 23 October Home screenshot showed the greeting, mode controls and character banner above lessons; the updated Home captures show the next lesson and current topic in that space. The user's lesson screenshots showed persistent character/card banners and large portraits; the updated lesson capture removes those while retaining exercise content.

Final successful build log: `/Users/fahricangenc/Library/Developer/XcodeBuildMCP/workspaces/i-w-fcce899fd3e8/logs/build_run_sim_2026-10-24T12-41-42-188Z_pid79400_f3c097a7.log`.
No reset control existed or was added, so destructive-reset testing is not applicable. Test stores use disposable UserDefaults domains; existing simulator progress was retained.

## 25 October correction: second Xcode project

The earlier successful build covered the nested, Git-tracked `Adim/Adim.xcodeproj` only. A second project at `outputs/Adim/Adim.xcodeproj` compiled the same source directory but omitted LearningPath.swift and LearningPathViews.swift. A fresh build of that outer project reproduced the user's missing TopicUnit, TopicProgress, TopicRecap, MotivationRecord and OrchidStage errors, including the failed-to-produce-diagnostic cascade.

Added both files to the outer project's file group and app Sources phase, and aligned its app/widget versions to 0.2.0 / 2. Its fresh Debug simulator build and subsequent build/run passed with zero reported errors or warnings. Log: `build_run_sim_2026-10-24T23-24-12-731Z_pid4544_7f13fe97.log` (UTC filename; 25 October Amsterdam). The local outer project is outside the Git repository; `docs/outer-project-redesign.patch` preserves that fix for review/reapplication. No app logic or saved-progress keys changed in this fix. This resolves the reproduced build failure, not a claim that every runtime behavior is bug-free.

## 6 December 2026: recap first-question loop

Moved active recap state into a presenter-owned `TopicRecapSession` for both Home and topic-list entry points. Saving an answer publishes store changes; the recap must retain its position and submitted feedback across presentation refreshes. Scoring, assistance rules, saved-progress keys and topic gates are unchanged.

Validation:
- RedesignStoreTests passed, including six-question retained-session regression cases in Dutch and English, assistance, substituted listening, duplicate submission and retry identity. These are model tests, not SwiftUI lifecycle simulation.
- ProgressionTests passed against curriculum.json; git diff --check passed.
- iPad Pro 11-inch (M5), iPadOS 27 simulator: used disposable progress to enter the English recap from Home, answered all six questions (including playback-gated listening), observed 6/6 completion, then confirmed “İstekler ve iletişim” unlocked while the subsequent topic remained locked.
- Temporary test-store wiring was removed; the final canonical build/run passed. The outer compatibility project also built successfully. Logs: build_run_sim_2026-12-06T12-41-56-057Z_pid11360_58e7521b.log and build_sim_2026-12-06T17-53-53-726Z_pid11360_f70165be.log in the local XcodeBuildMCP workspace logs.
- Physical iPad verification remains pending: install the updated build, open Konu tekrarı, submit question one, press Devam et, finish all six questions and confirm the next topic opens on passing. Dutch UI walkthrough remains pending; Dutch model regression passed.
