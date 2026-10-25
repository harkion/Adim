# 0.2.0 (2) — 2026-10-24 — Ders yolu ve orkide

- Ana ekran derslerle başlar: dil/seviye, günlük hedef, seri ve belirgin Devam et düğmesi.
- Dersler konu başlıklarında; konu sonunda altı soruluk tekrar. Beş yardımsız ilk yanıt sonraki konuyu açar. Önceden tamamlanan dersler ve başlanmış konular korunur.
- Ders ve tamamlama ekranları sadeleştirildi. Yardım düğmeleri görünür; ana eylem güvenli alanda. Filiz ve arkadaşları Öğretmenim bölümünde.
- Dinleme için normal/yavaş ses, açık metin yardımı ve dinleyemeyenler için farklı beceriyle tamamlama seçeneği. Yardımlı yanıtlar ve alternatif etkinlikler ayrı değerlendirilir.
- Çalışma günleriyle kalıcı büyüyen orkide, son yedi gün görünümü ve kayıtlara dayanan küçük başarılar.
- Ayarlar düzenlendi; gerçek uygulama sürümü, derleme numarası ve kısa Yenilikler bölümü eklendi.
- Bu güncelleme kursun CEFR bakımından tamamlandığı veya konuşma tanımanın gerçek cihazda doğrulandığı anlamına gelmez. Ayrıntılı doğrulama kapsamı: Audits/REDESIGN_VERIFICATION.md.

# 2026-10-23 — Optional recall challenges and actionable guidance

- Completed lessons offer “Kendini dene”: untimed writing from the Turkish prompt and listening-to-writing using existing lesson phrases.
- Help appears after an attempt. Retries and helped answers never count as independent first-attempt success. Each round keeps one history session; only the first result per phrase/skill is recorded.
- Challenge practice preserves completion, existing skill counts and saved progress. Sentence evidence and flashcard recognition remain distinct, with Dutch and English history separated.
- Filiz’s recurring-difficulty suggestions show the recent session evidence and link to the matching lesson or flashcard practice. Stale content destinations are omitted.
- Core/challenge, store persistence, streak and 19 server checks passed; full iPad Simulator build passed. A complete six-question challenge, help/retry, Enter submission, preserved completion, recurring guidance and its lesson link were exercised in the Simulator.
- Larger-text/VoiceOver runtime checks and real-device Ece speech recognition remain pending. See Audits/CHALLENGE_VERIFICATION.md.

# 2026-10-22 — Rename Ayşe to Ece

- Replace the character name in curriculum, generated lesson source, flashcards, character descriptions, tutor voice sample, speech hints and Turkish TTS segmentation.
- Remove the former character’s spoken-name aliases. Keep legacy internal character/artwork identifiers and lesson IDs stable.
- Core regression checks pass, including Ece recognition hints and Turkish voice segmentation. Real-device recognition of Ece still needs testing.
- Next: inspect existing personalized guidance and strong/weak-word tracking, then design harder versions of completed lessons around that evidence.

# 2026-10-22 — Speaking highlight edge cases

- Preserve displayed word mappings when speech normalization combines number words or maths expressions, including English “twenty one” and Dutch “gedeeld door”.
- Confirmed the numeric-highlight regression failed before the fix; core tests, Swift syntax parsing and diff whitespace checks pass afterward. Real-device visual/audio verification remains pending.

# 2026-10-21 — Live speaking highlights

- Highlight and underline matching words in the speaking prompt as the best partial transcript changes, preserving the existing sentence layout and Adım colours.
- Match in sentence order, consume repeated words individually and reuse scoped character-name variants. Revisions can remove earlier highlights.
- Highlights are recognition feedback only; final grading still waits for a final result and checks recognition alternatives.
- Automated checks cover partial speech, corrections, repeated words and English/Dutch names. Device visual and audio testing remains pending.

# 2026-10-21 — Speech recognition uncertainty and lesson browsing

- Add cautious missing-word/changed-wording feedback and explicit no-speech guidance.
- Offer an in-place writing alternative after two speaking attempts; record the completed activity as writing, never as speaking success.
- Add transcript tests for four characters in three sentence positions across both languages, and a pending real-device recording checklist in Audits/SPEAKING_DEVICE_CHECKLIST.md.

- Supply character-name hints during speaking exercises and accept narrowly scoped spoken spelling variants without changing writing checks.
- Keep recognition alive after audio ends, show processing, and require a final result before grading. A six-second fallback ends stalled finalization without recording a learning mistake.
- Check up to five recognition alternatives while retaining the best transcript for display.
- Classify name-only substitutions or omitted names as uncertain; prompt a full-sentence retry without recording success or failure. Other sentence differences still use normal correction.
- Replace the home lesson list with an adaptive grid, title/subtitle search and a completed-lessons visibility filter.
- Core regression and syntax checks run. Real-device recognition, final-result timing and visual layout still need testing; no pronunciation score is inferred.

# 2026-10-17 — Transport, personal details and nature

- Add 12 A1 meaning/context cards and four introductory lessons per language: drive/travel/arrive; age/country/language; email/phone number/person; tree/sun/wind.
- Explain Dutch separable aankomen, kennen versus weten, and the possessive/demonstrative forms used in the examples.
- Audit ik reis as the verb reizen in the transport lesson without conflating it with the later journey noun de reis.
- Preserve all existing card IDs; A1 now has 517 cards and 119 lessons per language.
- New cards use Turkish meaning/context faces. Device layout, listening and speaking checks remain pending.

# 2026-10-17 — Shopping, school, work and health

- Add 13 meaning/context cards and five introductory lessons per language covering prices/checkout, school, working life and health vocabulary.
- Introduce the existing medicine and appointment cards at A1 instead of A2, preserving their IDs and saved progress. Link them to the new appointment lesson without creating duplicate cards.
- Teach bij in the checkout example explicitly. Each new lesson begins with meaning introduction before exercises.
- A1 totals: 505 cards and 115 lessons per language. Device testing remains pending.

# 2026-10-17 — Greetings, colours and ordinal numbers

- Add nine A1 meaning/context cards and three introductory lessons per language: morning/evening greetings and goodbye; black/white/grey; zero and ordinal second/third.
- Keep ordinal second separate from the existing unit-of-time card; preserve existing IDs and progress.
- Accept American gray alongside British grey in the new example.
- A1 now has 490 cards and 110 lessons per language. New cards use Turkish meaning faces, not photographs.
- Core tests and syntax checks cover the additions; device testing remains pending.

# 2026-10-17 — People, health, places and connections, batch 3

- Add 43 meaning/context cards and 13 introductory lessons per language: people, family, body, health, places, meals, home spaces, questions and sentence connections.
- Complete implementation of the initial 80-concept shortlist, with five supporting concepts across the three batches. The broader 29-area A1 review remains open.
- Expand the family filter to 16 cards and support three or four concepts per foundation lesson.
- Distinguish before lunch/voor de lunch from for/voor; accept I am sick alongside I am ill.
- A1 totals: 481 cards and 107 lessons per language. Core and syntax validation performed; device testing remains pending.

# 2026-10-17 — Time, frequency, descriptions and feelings, batch 2

- Add the next 20 shortlisted concepts plus usually/meestal: 21 cards and seven introductory lessons per language.
- Teach day parts, yesterday/week, frequency, quality/size/age and feelings through Turkish meaning cards and short contextual examples before practice.
- Explain day/days and dag/dagen in the week example, and the past use of was in the yesterday example.
- Accept common Dutch hunger/thirst expressions alongside the taught adjective forms.
- A1 totals: 438 cards and 94 lessons per language. Device testing remains outstanding; this does not complete the external A1 backlog.

# 2026-10-17 — Communication and daily actions, batch 1

- Introduce the first 20 external-review proposals plus question/vraag in seven short lessons per language.
- Add 21 meaning/context cards with Turkish guidance and bilingual examples; preserve the existing help/hulp noun separately from helpen.
- Reuse the introduction-first foundation flow in standard and guided lessons, including linked matching rounds.
- Cover asking/answering, saying/telling/knowing, thinking/needs/help, using/finding/learning, listening/speaking/waiting, opening/closing/washing, and starting/finishing/paying.
- A1 totals: 417 cards and 87 lessons per language. The wider external A1 backlog remains open.
- Core checks verify complete batch links, unique choices and introductions before practice. Swift syntax checks pass; device interaction and pronunciation still need user testing.

# 2026-10-17 — A1 everyday language and grammar coverage

- Add 111 meaning/context cards and 37 introductory lessons per language for everyday verbs, descriptions, time, questions, articles, negatives, requests, pronouns and family.
- Introduce meanings and usage before exercises in both standard and guided lessons.
- Add the Aile flashcard filter with nine cards, including three existing family cards promoted with stable IDs.
- Correct older lesson-card connections and preserve mixed-topic vocabulary when opening a lesson's card set.
- A1 now has 396 cards and 80 lessons per language. Every A1 card is linked to a lesson in each language.
- The lexical audit has no unresolved A1 vocabulary, grammar or later-level-card gaps in the current lesson text. Explicit contextual grammar and phrase components remain separately traceable; this is not a claim of full CEFR curriculum certification.
- Validation: Foundation core checks and Swift syntax parsing; live Simulator/UI validation remains outstanding due to the local toolchain issue.

# 2026-10-17 — Clear teacher identity and cast entry

- Replace the small cast link with a full-width portrait card below the teacher shortcut.
- Keep Filiz visibly leading the teacher example card, including when the page header scrolls away.
- Display guest portraits as small labelled examples instead of large teacher-like portraits.
- Restore the greeting lesson as the default A1 teacher topic; foundation ordering no longer silently changes that default.

# 2026-10-17 — Filiz and friends

- Preserve Filiz as the main teacher; add reference-matched Ayşe and Eren avatars and a new Misket avatar.
- Add an accessible cast page from Learn and guest introductions in relevant standard/guided lessons.
- Use the correct portraits in the he/she introduction examples; keep grammar meanings explicit.
- Continue vocabulary remediation with nine action cards and three lessons per language, introduced before production exercises.
- Add a dedicated foundation-card filter. Document visual identity, relationships, teaching constraints and generation prompts in CHARACTER_GUIDE.md.
- Current total: 282 A1 cards and 43 A1 lessons per language. Remaining vocabulary audit gaps are still tracked.

# 2026-10-17 — First A1 foundation sequence

- Add 21 meaning/context cards and seven introductory lessons per language: people, groups/object pronouns, be, have, requests, location and home/café vocabulary.
- Introduce recurring learners Ayşe and Eren and their cat Misket in text examples.
- Teach foundation card meanings before reading/listening/writing/speaking exercises.
- Move station and ticket to A1 without changing IDs, and link them to the station lesson.
- Add bill, sugar, without and please to café matching.
- This is the first audit-remediation batch, not completion of the A1–C2 vocabulary audit. New cards use explicit context text, not newly commissioned character artwork.

# 2026-10-16 — Keyboard submission and deferred lesson activities

- Enter checks typed answers in lessons, guided recall, bonus activities and reviews, and sends teacher-chat messages. Empty answers remain blocked.
- Skipped lesson activities return at the end before completion. Speaking can be replaced with writing, without awarding speaking mastery.
- Repeatedly deferring an activity keeps the lesson open; learners can still take a break without marking it complete.

# 2026-10-16 — Practice feedback in Gelişimim

- Record new phrase exercises and word matching locally, separately for Dutch and English.
- Suggest practice after mistakes in at least three of the latest five separate sessions. Three consecutive independent correct first attempts mark an item as stronger.
- Count only the first scored attempt per item and skill in each session; hints remain marked as assistance even after being hidden.
- Add skill-specific Turkish advice and links to repeat the lesson or practise the word. Matching evidence describes word recognition, not speaking mastery.
- Preserve existing lesson progress. Store at most 20 outcomes per item without raw answers, recordings or transcripts.
- Add regression checks for thresholds, retries, recovery, hints, persistence and language separation.

# Speaking answers — numbers and maths

- Accept speech-recognition digit and operator formatting for English and Dutch answers (for example, twelve / 12 and two plus three is five / 2 + 3 = 5).
- Preserve operator meaning, including subtraction and not-equal, and still reject incorrect values, operators and incomplete sentences.
- Keep writing checks unchanged. Add speech regression checks for numbers 1–100, every maths card and all current maths lesson equations.

# 2026-10-15 — Full lesson matching rounds and clearer visuals

- Teach and match the full linked vocabulary group in both lesson modes, split into balanced rounds of at most five pairs. Each round starts with word meanings and listening; the last round returns to the lesson.
- Replace generic symbols in expanded object lessons with subject-matched bundled photos. Show readable number ranges, equations and calendar labels for abstract concepts.
- Replace misleading direction photos with arrows and the unrelated Monday calendar photo with a day label.
- Replace mirror, trousers and tomato photos with visually checked reusable Wikimedia images; update in-app credits and source notes.
- Add tests for full round coverage, round sizes, successful matching and bundled expansion artwork. Core checks pass; full Simulator build remains blocked by local SwiftUI macro-plugin/Simulator service failures.

# 2026-10-15 — Complete A1 card-to-lesson links

- Link all 250 A1 cards to lessons in both Dutch and English, including the remaining 27 maths, household and everyday cards.
- Add Günlük yaşam 5 in both languages for cat, dog and flower, with three translated example phrases.
- Add regression checks for complete per-language coverage, valid card IDs and duplicate-free lesson decks.
- This completes explicit lesson links; broader exercise coverage and lesson image review remain separate follow-ups.

# 2026-10-02 — A1 lesson vocabulary links and refreshed photos

- Add 40 focused A1 lessons (20 per language): five number ranges covering 1–100, two maths groups, three calendar groups, four household groups, two produce groups and four everyday-life groups. Each lesson links its focused cards while the linked Kartlar view exposes the full group for extra practice.
- Mark an exercise lesson complete as soon as the learner reaches its finished screen, including when they use “Bugünlük bu kadar” after skipping steps. Skipped skills are still left unmastered so they can be practised again later; exiting before the finished screen still leaves the lesson unfinished.
- Replace the glass, washing machine, bucket, pillow, computer and phone card photos with clearer matching openly licensed images. Update the bundled source and license credits and keep all six assets offline.
- Connect shared A1 vocabulary to curated lesson matching steps: home uses glass, washing machine and bucket; routine uses bed, pillow and clock; directions uses phone, bag and shoe; introductions uses phone, computer and bag.
- Add a lesson-level “Kartlarla konuyu pekiştir” action in both lesson modes. It opens the lesson’s matching A1 card group so the full range or category can be practised without enlarging the lesson’s focused six-card matching step.
- Reuse the same `PictureWord` IDs in lessons and flashcards so speech, Turkish meanings and progress stay consistent.

# 2026-10-01 — Continuous flashcard rounds

- Add “not equal to” (≠), bringing A1 to 250 cards.
- Add a next-round button after completion, preserving topic, language, memory mode and 3/5/8-pair size. Prefer unseen cards and avoid the previous round where possible; small topics reuse only enough cards to fill the round.
- Move A1 filters below Start and display topics as large selected-state buttons, with a clearly labelled number-group control.
- Validate all three round sizes and small-topic fallback in core tests.

# 2026-10-01 — A1 vocabulary library

- Add 224 A1 concepts, bringing A1 to 249 cards: 100 numbers, 8 maths symbols, 23 calendar/season concepts, 35 fruit/vegetable words, 40 home words and 43 everyday words.
- Add A1 topic selection and ten smaller number groups. Preserve 3/5/8-pair rounds, automatic mismatch retry, speech and existing progress IDs.
- Bundle 97 additional visually checked web images with in-app source and license credits. Numerals, maths symbols and calendar labels are rendered locally as crisp text faces.
- Preserve existing lesson decks. New card IDs are ready for future lesson connections, but this release does not add those links.
- Add core checks for vocabulary uniqueness, number spellings and groups, all photo assets, and matching completion in each topic.

# Eight A1 photo replacements

Replaced milk, cheese, table, bed, shoe, clock, key and bag with matching web photographs. Visually inspected all eight files and updated their source and license credits. Shared assets apply to both languages and remain available offline.

# A1 flashcard visual and layout correction

Corrected the mismatched fallback imagery for all fifteen added A1 concepts with matching licensed web photos and drawings: banana, milk, egg, cheese, tomato, carrot, dog, table, door, key, bed, bag, shoe, bus and clock. Matching cards now use the correct concept image, bundled for offline use with source and license credits in the app. The matching sheet uses a wider content frame, a four-column-capable adaptive grid and slightly shorter tiles. Round labels now clearly indicate difficulty: Kolay · 3 çift, Orta · 5 çift, and Zor · 10 kart (5 çift); the hard round also starts with face-down cards. Lessons now expose the same level-specific matching activity near the top of both lesson modes.

Xcode build passed with zero errors and warnings.

# A1 curriculum expansion

A1 now contains twelve offline lessons per language (Dutch and English), covering introductions, family, home, time, shopping, directions, routines and weather. New lesson expressions reuse bundled lesson illustrations and remain available offline.

A1 flashcards now contain 25 shared concepts. The matching round offers 3 pairs, 5 pairs, or a clearly labelled 10-card round (5 word tiles plus 5 picture tiles). Existing matched progress and unseen-first shuffling are preserved. All card images are bundled for offline use; the fifteen added A1 images are licensed web photographs or drawings with in-app credits. A1 content is practice material, not a complete CEFR course.

Xcode build passed with zero errors and warnings.

# Scroll-responsive teacher controls

Scrolling more than 100 points down the teacher conversation narrows the navigation capsule's horizontal tab padding and expands the input field from a 44-point to a 64-point minimum height. Returning within 40 points of the top restores the compact composer and normal navigation. The separate thresholds avoid flicker. Tab labels and 44-point tap height remain intact. The transition respects Reduce Motion and the app's animation setting; other tabs retain normal navigation sizing. Build passed with zero warnings/errors; interactive iPad verification remains pending.

# Compact teacher composer

The teacher input and spoken-reply toggle now share a compact translucent rounded panel floating over the conversation. Removed the full-width opaque composer band, reduced padding, and retained 44-point send targets. Measured scroll clearance follows multiline input size and keeps the final reply reachable above the composer and navigation. Reduce Transparency uses an opaque panel for readability. Xcode build passed with zero warnings/errors; visual and keyboard verification on iPad remains pending because Device Hub inspection is unavailable.

# Bottom navigation and completion visibility

The main navigation uses a text-only glass capsule at the bottom, with native interactive Liquid Glass on iOS 26, a sliding neutral selected pill and green selected text. Reduce Motion and Reduce Transparency preferences remain respected. Kartlar remains available alongside the other destinations. A retained page container preserves tab state without a native top tab bar. The capsule floats over full-height pages without an opaque full-width backing strip. Measured scroll margins keep the last rows reachable, and the teacher composer clears the capsule. The original cream backgrounds and language-selector appearance are restored for both languages. Completed lessons have a green highlight, checkmark and Tamamlandı label.

The current source builds with zero warnings/errors. Device Hub accessibility inspection times out, so final visual comparison on iPad remains pending.

# Picture matching cards

Added Kartlar, an offline picture-to-word matching activity with 60 illustrated/photo concepts (10 per A1–C2 practice group), Turkish meanings and memory cues, and Dutch/English words sharing each image. Start with three open pairs; optionally choose five pairs or face-down memory play. There are no timers or lives. Wrong pairs remain visible until retry; completed pairs are saved per language, and unseen concepts are prioritized in shuffled rounds. Completion uses the existing optional animation and sound settings.

Both lesson modes include Resimli kelime molası for the current language and level. This is a vocabulary break; it does not mark the lesson complete or change CEFR progress. The card library offers word playback and an offline credit list with source/license links. Abstract vocabulary uses visual associations explained in Turkish. These are practice groups, not a complete or certified CEFR curriculum.

All 60 assets are bundled: one original generated apple illustration and 59 licensed photos/drawings/diagrams. See Artwork/FLASHCARD_ASSET_NOTES.md and FLASHCARD_SOURCES.json. The teacher illustration is unchanged. No Render or Groq redeployment is needed.

Validation: core model checks passed, including self-selection, mismatch blocking/retry, correct matches, completed rounds, 60 unique concepts and 10 per level. All image asset references resolve and all 60 files have distinct hashes. Xcode iPad Simulator build passed. Simulator checks verified a mismatch/retry, three matched pairs and completion, face-down reveal, saved badges, credits, and the short-lesson card shortcut returning to the same step. Real-device voice quality and comprehensive VoiceOver/Dynamic Type testing remain user checks.

# Spoken teacher replies and keyboard-friendly names

New teacher replies are read automatically using Apple voices, with a persistent toggle and per-reply replay/stop controls. Sending another message or leaving the teacher stops playback. Inline Markdown is rendered for display and removed for speech. Sentence language detection chooses Turkish or the learning language; mixed-language sentences and short examples may be misclassified. No cloud audio service or server changes.

ASCII Ayse is accepted for Ayşe in written exercises; Dutch accents remain significant. English/Dutch keyboard autocorrection is disabled in the teacher composer. Core checks passed including acceptance of the name variant and rejection of different names; Xcode build and Simulator launch succeeded. Audible playback still needs user verification.

# Audio-session performance fix

Moved all explicit AVAudioSession category and activation/deactivation calls to a shared serial background queue. Speech and feedback sounds use the same queue. Ownership and revision checks reject stale completions and prevent old views from deactivating newer audio sessions. UI state and speech-recognition callbacks remain on MainActor. Xcode build succeeded and the app launched in the iPad Simulator. Full recording/playback stress testing and real-device validation remain pending. This change does not repair Simulator voice catalog decoding or duplicate Apple accessibility class warnings.

# September 14 · permissions, voices and Groq diagnostics

Added an explicit Settings permission request without recording; microphone and speech requests no longer block one another. Female voice selection now includes regional language variants and displays locale labels. Groq 401 and 403 have separate safe diagnostics; gateway trims provider configuration whitespace and supplies an explicit User-Agent. All 19 server tests pass and the app builds/runs in Xcode Simulator. Real-device recording, downloaded voice playback and deployed Groq success remain to be verified.

# iPad screenshot layout follow-up

Settings now uses a centered reading width. Lesson illustrations are larger on iPad and retain the full artwork. Lesson navigation bars use an opaque background, and leaving a lesson shows both Devam et and Ara ver in an alert. Verified the Settings layout, illustration size and two-button alert in the landscape iPad Simulator. Lessons remain scrollable. Real iPad microphone and successful Groq response still require retesting.

# iPad troubleshooting update

Added a live Groq connection-test button, specific safe connection errors, voice download instructions, cached voice-picker lists, an opt-in system-voice fallback, visible speed-slider labels, recognition lifecycle changes and wider centered iPad content. See IPAD_TROUBLESHOOTING.md for validation and outstanding device checks. Redeploy Server/server.py to receive detailed Groq error categories.

# iPad orientation warning fix

Declared all four iPad interface orientations, including upside-down portrait, using UISupportedInterfaceOrientations~ipad. iPhone orientations remain unchanged.

# App icon update

Added an opaque 1024 × 1024 Filiz portrait app icon for iPhone and iPad through the AppIcon asset catalog. Existing opening, language/level, exercise and completion animations remain enabled unless the user disables animations or enables Reduce Motion.

# Offline expansion · 40 lessons

- Added 24 lessons (12 per language), preserving all existing IDs and saved progress.
- 120 expressions now have Turkish meanings, teaching hints, memory cues and valid illustration filenames. Seven offline scenes are shared by topic.
- Repaired the flat repository’s Xcode project paths and removed its reference to the unavailable eighth illustration. Both project layouts now reference existing assets.
- Content is CEFR-labelled practice, not a complete course or a validated proficiency assessment. Educator review is still pending.
- Render is live according to the user. Authenticated app-to-Groq testing remains pending the app token being entered on the device.

The previous release history follows; its lesson counts describe earlier versions.

# Adım · feedback update

## What changed

- Seven new painted lesson illustrations match Filiz’s style and replace symbol pictures across all 48 expressions. Topic scenes are shared across languages, and opinions/nuance share a conversation scene. Phrase-specific Turkish memory cues remain.

- Filiz is now a soft, original illustrated woman teacher, replacing the vector sprout. The transparent artwork is bundled into the app and works offline.
- Female voices are selected for Turkish, Dutch and British English. Within each language, the highest-quality available female voice is the default. Settings allow choosing another installed female voice and previewing the Turkish guide. If no female voice exists, the app explains that a download is needed rather than substituting a male voice.
- The default speech rate is now a relaxed 0.42; a manually saved speed remains adjustable. Pitch is natural, not artificially raised to imitate a female voice.
- Turkish names in target-language sentences are spoken with a Turkish voice. Known lesson examples inside Turkish explanations use the target-language voice. Voice changes can introduce a small pause; device listening tests are still needed.
- **Alıştırma** remains the short reading, listening, writing and speaking sequence.
- **Filiz’le ders** is now a separate guided flow: visual explanation → construct the phrase from shuffled word tiles → recall it in writing. Speaking practice is offered in the exercise mode. Finishing either complete flow counts as completing the lesson; this is not a proficiency assessment.
- **Öğretmenim → Bana öğret** starts a teacher-led session. Offline it teaches the current topic using prepared explanations and three answer-checked recall questions. Online, the gateway gives Groq a dedicated teaching instruction that asks it to lead, wait for an answer, explain corrections and seek consent before harder tasks.
- Offline help offers nine topics including memory cues, word chunks, use in daily life, listening, review and encouragement, plus an answerable recall question. Arbitrary offline questions are clearly identified as unsupported.
- Each of A1, A2, B1, B2, C1 and C2 has a distinct accent color, always accompanied by its text label.
- All 48 existing expressions have a visual association and Turkish memory cue. Visuals are shown during learning or hints; listening answers are not automatically exposed.
- Opening, language/level transition, exercise transition and completion animations. The illustration gently scales during greetings/celebration. Both the app toggle and iOS Reduce Motion are respected.
- Quiet, locally synthesized success, completion and language-change sounds. They can be disabled and respect the silent switch.
- Speech recognition prefers on-device processing where supported. Unavailable simulator speech now gives a specific explanation instead of assuming there is no internet.
- Completed lessons move behind unfinished lessons. Reopening a completed lesson changes phrase order, answer choices are shuffled, and in-session repeats change the phrase sequence. Nothing moves to a higher CEFR level automatically. Shuffling does not generate new course content.
- Tutor network timeout increased to 90 seconds to tolerate a sleeping test server. Added `/health` for hosting health checks.

## Validation and limits

After adding lesson illustrations: Simulator SDK build, Swift core checks and all 16 server tests passed again. All seven images were visually inspected and verified present in the built app bundle. The latest lesson-image layout has not yet been checked in the running Simulator.

Unsigned iOS Simulator SDK builds pass. Swift checks cover curriculum decoding, both languages and all levels, answer variants, progress serialization, visual coverage, non-repeating shuffle, Turkish-name speech boundaries, mixed-language guidance and offline help. All 16 gateway tests pass, including teacher mode, legacy requests, health response, validation, authorization and upstream failures.

A complete guided Dutch lesson was exercised through the live Simulator UI, including word tiles, recall, the completion screen, saved daily progress and reordered recommendations. B2 color changes were visually checked. After the artwork update, the illustration was verified visible in the running app, the offline teacher accepted Hello and advanced at the same level, and the final voice-picker screens were inspected. The Turkish list offered Yelda; the voice preview action ran without an app-visible error. Audio quality was not assessed by listening.

Human assessment of voice warmth, name pronunciation, sound volume, microphone recognition, VoiceOver and very large text still needs an iPhone. The simulator has logged Apple audio-device and voice-catalog errors. No live Groq call or Render deployment has been performed.

Content remains 16 sample lessons / 48 expressions. This update improves the experience; it is not a complete A1–C2 course or certification system. Open-ended AI teaching is optional and needs a configured server; generated replies are not guaranteed correct.

## Where to test

- **Ayarlar → Ses ve hareket → Filiz’in sesini dinle**: calm Turkish voice preview and speed/voice choices.
- **Öğren → Filiz’le ders**: the newly distinct guided lesson.
- **Öğretmenim → Diğer sorular**: additional offline help.
- **Öğretmenim → Bana öğret → Derse başla**: prepared offline teaching or live AI when enabled.
- Finish a lesson, return to the path and reopen it to check repeat variation.

## 2026-09-19 — Wider matching game, daily reminders, A1 lesson photos

- Size the iPad matching presentation itself to a preferred 1100 × 760 points (system constrained on smaller screens), including the cards opened from lessons. Six cards use three columns; ten cards use five columns when the window is wide enough. Card pictures are taller.
- Settings now offer an opt-in daily local notification, a time picker, permission recovery link, and a 10-second test notification. Reminders work offline and use one stable request identifier, so changing the time replaces the existing schedule. Disabling removes pending daily/test requests.
- Replace the reused A1 expansion artwork across 14 lessons / 42 phrases with subject-relevant bundled photos. Six new Commons images have in-app source/license links. Correct the Dutch family hint to “Moeder.” See Artwork/LESSON_PHOTO_NOTES.md.
- Core checks pass for 54 lessons, 162 expressions, existing card matching behavior, and all referenced image files. Final Xcode Debug build succeeded with no issues (19 September, 17:40). Simulator UI access currently times out; actual notification delivery and final layout still need a device check.

## Lesson matching steps

- Practice lessons now sequence reading/listening, one topic matching step where available, then writing/speaking. The home screen and lesson progress use the actual step count.
- Three-pair matching includes a vocabulary preview, retries, and a completion gate; it resumes the current lesson without a modal. Guided lessons include it after the initial teaching stage.
- Curated A1 decks cover both café lessons, home, shopping, routine and weather in both languages. Other lessons retain their regular activities until three distinct suitable images are available. No random level-wide cards are inserted.
- Core checks verify order, optional step count, distinct images, bundled assets and round completion. Exams remain a proposal, not an implemented feature.
- Final Xcode build succeeded with no issues (19 September, 18:00). Simulator interaction remains unavailable; the embedded step needs a device walkthrough.

## 2026-09-19 — Family matching, A1 reviews, draggable sentences

- Family lessons in both languages now use distinct family, mother and brother photos, with a three-pair matching step. The two new Pexels photos are bundled offline and credited in the app.
- Öğren → A1 → Mini ve seviye tekrarları offers four six-question mini reviews and one 24-question level review per language. Each unlocks after its covered lessons are completed. Attempts are untimed, cover reading/listening/writing, save results locally, and offer topic feedback, missed-question practice and fresh retries. These are practice reviews, not CEFR certification.
- Guided sentence building supports tapping and dragging words into the answer, reordering words, and returning them to the bank. Accessibility actions also support left/right movement.
- Core checks cover review coverage/unlocking/result encoding, family artwork, matching, and sentence reordering. Xcode Debug build succeeded with no issues at 23:52. Simulator UI automation remains unavailable; gesture feel and the review walkthrough still need device testing.

## 2026-09-20 — Streak widgets and twice-daily reminders

- Added a WidgetKit extension with small/medium Home Screen widgets and inline/circular/rectangular Lock Screen widgets. Both use the app's completed-lesson days via the `group.com.adim.language` App Group. Completing a lesson publishes the new history and requests a widget refresh. Midnight timeline entries update today's completion state and expired streaks.
- Home now explicitly labels the daily streak. Review entry and review controls use a soft purple accent on the existing cream background.
- Opt-in reminders now schedule two daily local alerts, at 09:30 and 17:30 by default, with separate editable times in Settings. Existing enabled reminders migrate on app activation. The legacy single alert is removed; disabling removes both alerts and the test request.
- Streak tests cover today, yesterday, missed days, gaps and the Amsterdam daylight-saving transition. Existing core checks pass. App and widget extension compile in Xcode. Widget placement/sync and notification delivery need a real-device check.

### Widget setup and testing

Build/run the Adim app target, which embeds AdimWidgets. Both targets must use the same signing team with the `group.com.adim.language` App Group enabled in their provisioning profiles. Xcode's automatic signing is configured; if device signing requests App Group registration, complete that setup with your developer account.

Add “Adım / Günlük adım” from the Home Screen widget gallery or Lock Screen customization. Complete a lesson and check the streak and today's checkmark. Widgets refresh on the system's schedule, not necessarily instantly. The shared data is only the set of completed-lesson dates; existing app progress stays in its original storage.

In Ayarlar, enable “Sabah ve akşam hatırlat,” grant notification permission, and check both times. Use the test button with the app in the background to check delivery. Focus and system notification settings can affect presentation.

## Widget contrast fix

- Home Screen widgets now pair explicit foreground/background colors: deep green text on cream in light appearance, warm white text on dark forest green in dark appearance. The smaller labels use stronger weights and the streak number uses bold rounded, monospaced digits.
- Lock Screen and tinted rendering retain system-controlled foregrounds. Added small/medium light/dark widget previews.
- Calculated full-color text contrast is at least 5.8:1 in light mode and 10.1:1 in dark mode.

## Matching round flow — 20 September

- Easy/medium/hard now use 3/5/8 pairs. Face-down mode remains an independent option; choosing Hard no longer forces it on.
- Eight-pair rounds use four columns at iPad widths; smaller windows retain the readable two-column layout.
- Incorrect pairs show “Tekrar deneyelim” with an orange selection outline and reset automatically after 0.8 seconds. Removed retry buttons from standalone and embedded lesson matching. Correct matches remain, and leaving the view cancels the pending reset.
- Core checks pass. Xcode build succeeded with no issues at 12:41; automatic reset timing and layout need device walkthrough.
