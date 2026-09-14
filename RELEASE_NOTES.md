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
