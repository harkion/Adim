# Adim learning redesign implementation plan

> Execute natively using superpowers:executing-plans; preserve the committed baseline and saved data.

Goal: learning-first navigation, compact exercises, truthful recaps and lasting orchid motivation.
Architecture: reuse SwiftUI screens, LearningStore and existing history; additive, versioned progression only after migration approval. No new services. Original native orchid drawing.
Tech stack: Swift 5 mode, iOS 17+, SwiftUI; installed Xcode 27.
Spec: user's eight-part redesign request in this chat (23 October 2026).

## Constraints
- Keep lesson IDs, Ece/Filiz identity, speech behavior, separate language evidence and harder practice.
- Existing bottom navigation style remains; layouts use readable semantic fonts and accessible scrolling.
- One coordinated minor release (current 0.1.0/1; target 0.2.0/2 when ready to distribute), no per-compile bumps.
- Approved recap: 6 questions, pass with 5 independent first-attempt answers; unlimited retries, hints excluded, technical audio fallback gets no listening credit.
- Approved migration: preserve completed lessons and every topic already started; recaps unlock later topics. Infer started only from saved completion, lesson skills or phrase history.
- Approved orchid: stages at 0, 3, 7, 14, 21, 30 distinct qualifying local days, shared across languages; completed lessons/reviews qualify once per day. Historical days count without old celebrations.

## Sequence
- [x] Layout: AdimApp HomeView, LessonView, GuidedLessonView, Experience shared controls, TutorView settings and secondary character access. Build and portrait/landscape screenshots.
- [x] Units: inspect generated curriculum titles/metadata, define semantic units retaining IDs; test coverage, stable ordering, access migration, 5/6 independent recap scoring, retries and technical fallback. Integrate into HomeView.
- [x] Listening: reuse listen/select, normal/slow audio, explicit assisted transcript, non-listening alternative; audit course-specific tips. Test evidence boundaries and regressions.
- [x] Motivation: approved day milestones, native orchid, combined completion feedback, weekly activity and modest evidence-backed awards. Test dates, deduplication, migration and relaunch.
- [x] Settings: preserve all existing controls, bundle version/build and short Turkish release notes. Increment once for distribution; document workflow.
- [x] Verify: core/store/streak and new progression tests, full app build, simulator orientation/text/input/accessibility checks, focused launch-readiness report and device checklist.

## Review focus
- Preserve completed lessons and started topics under the approved migration; historical completion is not a recap pass.
- Hints/retries/fallbacks must never silently become independent listening/speaking evidence.
- Same-day replay and app relaunch must not duplicate growth or awards.
- Large text and keyboard must not hide action controls or feedback.
- Local calendar/date changes must preserve earned growth; no wilting or guilt messaging.

## Handoff
Implementation and automated/build/simulator checks completed on 24 October. This is not a distributed release. Remaining physical-device speech, software-keyboard, spoken VoiceOver and milestone-animation checks are explicitly listed in `Audits/REDESIGN_VERIFICATION.md`; the verification checkbox does not assert those passed.
