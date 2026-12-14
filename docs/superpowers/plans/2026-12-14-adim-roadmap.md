# Adım • Development roadmap

Planning only. Stages below are proposals. No provider, redesign or implementation approved by this document.

## 0 · Before code

- [x] Record the [current brand and proposed motion language](../../BRAND.md), reconcile cast names, and preserve the postponed palette decision.
- [x] Review [public security disclosures, licensing and paywalls](../../TOOL_REVIEW.md). No new dependency required for the first iteration.
- [ ] Before any third-party trial, choose a specific artifact and complete its security and rights review. Before any purchase, agree on a budget and an exit path.
- [ ] Confirm scope for the first speaking pilot. Keep other work independently reversible.

## 1 · Make speaking less frustrating

- [ ] In Tests/CoreTests.swift reproduce the contracted English cases and Dutch restarts. Include wrong numbers, missing negation, repeated words, wrong names and changed verbs. In Models.swift accept only reviewed equivalents. A hesitation can prompt support without blanket fuzzy acceptance.
- [ ] In SpeechService.swift distinguish preparing, recording, processing and unavailable states. Test clipped starts, silence, pauses and cancellation. In LessonView.swift show actual input readiness, a manual finish and immediate writing alternative. Keep substituted evidence separate.
- [ ] Compare the baseline and pilot with the same short and long Dutch and English prompts on the intended iPad. Count false rejections, false acceptances, retries and time to feedback. Use consented sessions and aggregate notes only. Reject any regression on meaning-changing errors.
- [ ] If capture fails, evaluate Silero. If transcription fails, compare multilingual WhisperKit. Test one variable at a time, offline and on slower hardware. Do not send learner audio to another provider by default.

## 2 · Motion and cues

- [ ] Follow the [reusable toolkit plan](../../MOTION_SOUND.md) and [ECC review](../../ECC.md). Prove one original match cue in a second project before expanding the library. Keep optional CC0 assets separately documented.

- [ ] Start with SwiftUI in Experience.swift and SentenceAssemblyView.swift. Prototype one token placement, one Filiz response and one completion gesture. Verify controls stay responsive, reduced motion works and audio never competes with speech. Record short clips. Consider Rive or Lottie only for an identified gap.

## 3 · Connected stories and continuation

- [ ] Pilot İlk merhaba → Küçük bir rica → Sessiz bir sabah in both courses. Katya meets John. John asks Filiz for help with his bag. In the next episode Misket turns up on John’s book. Review speaker continuity and vocabulary before changing scripts. Preserve IDs and interrupted story positions.
- [ ] In LearningPath.swift, LearningPathViews.swift and LessonView.swift derive the next action from remaining lessons, story and recap. Example teaser for the second story — “John’un çantasında ne var?” Reveal no answer. Keep replay, a clear exit and the existing 5/6 gate. Check the last topic separately.

## 4 · Gentle reasons to return

- [ ] Prototype optional second and third activities in AdimApp.swift and Store.swift. Preserve one qualifying day, permanent orchids and existing challenge rules. No lost rewards or pressure. Check same-day replay, midnight, migration and widget consistency before rollout.

## 5 · Expand what works

- [ ] Review whether learners choose another activity and whether they can stop comfortably. Expand to Filiz’s exhibition and Misket’s adventures only after the pilot. Garden appearances must reflect earned plants and never gate dialogue.

## 6 · Optional narration

- [ ] Review ElevenLabs terms, budget and account availability again. Use authenticated Render for reviewed scripts, server-only keys, cache separation, safe errors and device speech fallback. Verify one permitted live request, pacing and interruption before rollout. Keep recognition separate.

For every implementation stage follow [verification](../../VERIFICATION.md). Run focused failing checks first, then local regression, relevant simulator routes and device checks. Save evidence, remaining risks and rollback instructions per logical commit. No prior trace counts as a fresh run.
