# Adım

See [development rules](AGENTS.md) and [verification steps](docs/VERIFICATION.md). Run `./Tests/check.sh` for local regression checks on macOS.

A Turkish-first iPhone and iPad language-learning app for an adult beginner. Built in native SwiftUI, with a warm cream and forest-green interface, large buttons, no lives, no ads, and no penalties for mistakes.

See **RELEASE_NOTES.md** for the feedback update, illustrated teacher, female voices and new teaching modes.

[Brand guide](docs/BRAND.md) · [Roadmap](docs/superpowers/plans/2026-12-14-adim-roadmap.md) · [Motion and sound](docs/MOTION_SOUND.md) · [ECC and security](docs/ECC.md)

## Picture matching cards

Open **Kartlar** for **300 offline vocabulary cards**: 250 A1 concepts and ten at each of A2–C2. A1 has topic filters for numbers 1–100 (with groups of ten), maths, calendar/seasons, fruit/vegetables, home items and everyday vocabulary. Both languages share the same photos or numeral/symbol/calendar faces, with Turkish support and speech. Choose 3, 5 or 8 pairs and optionally enable face-down memory mode. Unseen words are prioritized; mismatches reset automatically. A1 vocabulary is also practised inside focused number, calendar, household, produce and everyday-life lessons; each linked lesson opens its matching group with “Kartlarla konuyu pekiştir”.

Image credits are available inside Kartlar and in `Artwork/FLASHCARD_ASSET_NOTES.md`. Licensed images retain their individual licenses. Upper-level images are memory associations, not literal definitions or proof of CEFR mastery. No backend update is required.

## Open and run

1. Open `Adim.xcodeproj` **inside this Git repository, beside README.md**, in Xcode (iOS 17 or later). A second project exists one directory above on this workstation and reads the same sources; both must include new Swift files in their app target. The outer project is outside this Git repository. Its 0.2.0 source-membership/version fix is retained in `docs/outer-project-redesign.patch` (already applied locally; from the parent folder, `git apply --check Adim/docs/outer-project-redesign.patch` checks applicability before applying to another unchanged copy).
2. Select the **Adim** scheme and an iPhone simulator, then Run.
3. For a physical iPhone, select your Apple development team under **Signing & Capabilities**. Change `com.adim.language` if a unique bundle identifier is required, then select the connected phone and Run.
4. Choose Hollandaca or İngilizce on the Turkish welcome screen. No AI setup is needed for the lessons.

The project has no third-party iOS dependencies. Device signing and distribution are not configured. Apple signing/distribution requirements are separate from the app having free lessons.

## Implemented

- Turkish onboarding, navigation, exercise instructions, hints, feedback, settings and coaching.
- Dutch (`nl-NL`) and British English (`en-GB`), with separate saved completion and skill practice counts.
- **Kısa alıştırmalar:** reading comprehension, listening comprehension, constrained writing and speaking, 12 steps per lesson.
- **Filiz’le ders:** a distinct visual explanation, word-tile construction and written recall flow. **Öğretmenim → Bana öğret** provides prepared offline teaching or optional Groq teacher-led conversation. These are not live human lessons.
- Apple text-to-speech with relaxed female voices, per-language voice selection and Turkish-name handling. Speech recognition with permission handling, partial transcript, a 25-second limit, cancellation on dismissal/backgrounding, and a skip option.
- Gentle retry feedback, optional hints, daily completed-lesson goal, streak, and an explicitly optional challenge. No automatic CEFR promotion or difficulty increase.
- Offline Turkish help about the current expression; optional Groq-backed free-form Turkish tutoring via an authenticated gateway.
- Local progress persistence and Keychain storage for the gateway access token.
- Native Dynamic Type fonts and labelled controls. Full VoiceOver and large-text device QA remain to be performed.

## Content and CEFR scope

There are **94 offline practice lessons and 282 expressions**: 32 A1 lessons per language, plus three at each of A2, B1, B2, C1 and C2. A1 is divided into short number ranges, maths, calendar, household, produce and everyday-life groups. Each expression has a Turkish meaning and teaching hint. The upper-level samples illustrate language complexity, but sentence drills alone cannot assess those levels.

The six-level journey uses CEFR learning goals. This is **not a complete A1–C2 course, placement test, CEFR certification, or validated proficiency score**. All levels are manually explorable; completing or repeating a lesson never certifies a level. In exercise mode, reaching the end records the lesson as complete; skipped exercises remain unmastered and can be practised again. In guided mode, completing the explanations, word construction and written recall completes the lesson; speaking is practised separately. Successful skill practice is retained. Repeating identical expressions does not inflate unique skill counts. An interrupted lesson starts again when reopened.

Writing compares the taught expression and curated alternatives, ignoring case, punctuation and whitespace. It does not grade unrestricted writing or accept every possible valid translation. Speech matches the recognized words; it is not a pronunciation assessment. The UI explains this distinction.

For a full course, add teacher-reviewed units covering CEFR reception, production, interaction and mediation; varied real-life listening; open-ended writing; extended dialogue; review scheduling; and validated assessment rubrics. Dutch and English educators should review the samples before treating them as production course material.

The original curriculum lives in `Adim/curriculum.json`; the focused A1 expansion is defined in `Models.swift` so its number ranges and card groups stay alongside their matching logic. Keep lesson IDs stable to preserve saved progress. Each lesson needs three expressions with distinct Turkish answers because its choice exercises use those expressions as distractors. Add a curriculum validation test if changing this structure.

## Optional online teacher

The default experience works without Groq. Text-to-speech uses available system voices; speech recognition may need an internet connection and Apple services. Text lessons and prepared hints do not need a server.

The app must **not contain the Groq API key**. `Server/server.py` keeps it server-side and exposes `POST /chat`. The app stores only a separate, revocable gateway token in Keychain. The gateway forwards a maximum of eight messages and the current expression, not recordings or the learner's saved progress.

On your server, provide environment variables through your host's secret manager or terminal environment:

- `GROQ_API_KEY`: your Groq API key.
- `GROQ_MODEL`: a currently available chat model ID from your Groq account. Model availability is intentionally not hard-coded.
- `ADIM_APP_TOKEN`: a random private access token of at least 32 characters, e.g. generated with `python3 -c 'import secrets; print(secrets.token_urlsafe(32))'`.
- `PORT`: optional; defaults to `8080`.
- `ADIM_BIND`: optional; defaults to `127.0.0.1`. Set to `0.0.0.0` only if your container host requires it and exposes the service through HTTPS.

Run `python3 Server/server.py`. Place the service behind an HTTPS reverse proxy or managed HTTPS endpoint. The iOS app requires HTTPS; it does not relax App Transport Security. Do not expose the plain HTTP development server directly to the internet.

In **Ayarlar → Kurulum · uygulamayı yöneten kişi için**, enter the HTTPS base URL and `ADIM_APP_TOKEN` and save. Then turn on **Çevrim içi öğretmen** after reading the Turkish disclosure. Enter the base URL without `/chat`.

The gateway is designed for one family: it authenticates requests, restricts input sizes/roles/languages, limits requests to 15 per minute per running process, times out upstream calls, and suppresses request logging. It has no database. Your hosting provider and Groq have their own data handling policies. For a public multi-user app, replace the shared token with individual authentication and persistent per-user quotas, and use a production application server. Prompt instructions encourage consent before harder tasks, but model output is not deterministic; the app itself never changes a level based on a model reply.

Groq's free plan is rate-limited, and server hosting may have separate costs. An unavailable or rate-limited tutor shows a Turkish explanation and the prepared lesson hint. No credentials or server have been provisioned, and live Groq calls have not been tested.

## Validation

The initial unsigned Debug build for the iOS Simulator SDK succeeded with Xcode. Automated checks cover all 40 lessons and 120 expressions, both language paths and all six levels, answer variants/normalization, saved-progress serialization, gateway input validation, authentication, upstream failures and quota behavior.

Run server checks:

```sh
python3 -m unittest discover -s Tests -v
```

Run the dependency-free Swift checks from this folder (use an appropriate writable scratch directory):

```sh
mkdir -p /tmp/adim-checks
swiftc -module-cache-path /tmp/adim-checks/cache Models.swift OfflineTeacher.swift Tests/ChallengeChecks.swift Tests/CoreTests.swift -o /tmp/adim-checks/core-tests
/tmp/adim-checks/core-tests curriculum.json
swiftc -module-cache-path /tmp/adim-checks/cache Models.swift LearningPath.swift SentenceAssembly.swift Store.swift StreakSnapshot.swift Tests/ChallengeStoreTests.swift -o /tmp/adim-checks/store-tests
/tmp/adim-checks/store-tests
swiftc -module-cache-path /tmp/adim-checks/cache Models.swift LearningPath.swift Tests/ProgressionTests.swift -o /tmp/adim-checks/progression-tests
/tmp/adim-checks/progression-tests curriculum.json
swiftc -module-cache-path /tmp/adim-checks/cache Models.swift LearningPath.swift SentenceAssembly.swift Store.swift StreakSnapshot.swift Tests/RedesignStoreTests.swift -o /tmp/adim-checks/redesign-store-tests
/tmp/adim-checks/redesign-store-tests
swiftc -module-cache-path /tmp/adim-checks/cache StreakSnapshot.swift Tests/StreakTests.swift -o /tmp/adim-checks/streak-tests
/tmp/adim-checks/streak-tests
```

Command-line Simulator access was restricted, but testing through Xcode and the visible Simulator became available. A full guided lesson, completion, persistence and reordered recommendations were checked this way. See RELEASE_NOTES.md for coverage. Voice quality and actual microphone recognition still need a physical iPhone; a live Groq/Render connection remains untested.

See **RENDER_SETUP.md** for the complete step-by-step account and app connection walkthrough.

## Render test deployment

With the contents of this Adim folder at your repository root, create a Render Python Web Service:

| Setting | Value |
| --- | --- |
| Root directory | `Server` |
| Build command | `python3 -m py_compile server.py` |
| Start command | `python3 server.py` |
| Health check path | `/health` |
| Environment | `GROQ_API_KEY`, `GROQ_MODEL`, `ADIM_APP_TOKEN`, `ADIM_BIND=0.0.0.0` |

Keep the key and app token in Render's secret environment settings, outside the repository. Render supplies `PORT`. Use the latest server.py so the dedicated `teacher` mode is available. The `/health` response checks that the server process is alive; it does not validate Groq credentials. Once deployed, enter the service's HTTPS base URL and the **app token**, not the Groq key, in the app's owner setup section.

Render's free instances sleep after idle periods, so the first response can be slow. The app now waits up to 90 seconds and can still time out; a retry is manual. This small Python server is suitable for family prototyping, not a public multi-user production service. See [Render web services](https://render.com/docs/web-services) and [free service limitations](https://render.com/docs/free).

## References

- [Council of Europe: CEFR levels and competence profiles](https://www.coe.int/en/web/portfolio/the-common-european-framework-of-reference-for-languages-learning-teaching-assessment-cefr-)
- [CEFR descriptors](https://www.coe.int/en/web/common-european-framework-reference-languages/cefr-descriptors-search)
- [Groq rate limits](https://console.groq.com/docs/rate-limits)
- [Groq security onboarding](https://console.groq.com/docs/production-readiness/security-onboarding)
- [Groq API reference](https://console.groq.com/docs/api-reference)
- [Apple speech recognition authorization](https://developer.apple.com/documentation/speech/sfspeechrecognizer/requestauthorization(_:))

## Offline expansion

24 additional lessons bring the total to 40 lessons and 120 expressions. Every expression includes an illustration filename, a Turkish meaning, a teaching hint and a memory cue. Seven bundled scenes are reused by topic, not 120 unique pictures. Existing lesson IDs are preserved. The new content has not been reviewed by language educators and does not constitute a complete or certified A1–C2 course.

### A1 vocabulary practice (October 2026)

All 250 A1 cards link to lessons in both languages. Expanded lesson matching covers each linked group in consecutive rounds of up to five pairs, each preceded by meanings and listening. Object phrases use bundled subject photos; number, maths and calendar phrases use readable text visuals. Photos cue the subject rather than depicting every sentence action or spatial relationship.

## Practice feedback

Gelişimim uses new on-device practice outcomes to suggest what to revisit. It keeps Dutch and English separate and distinguishes word recognition from phrase skills. At least three mistakes in the latest five separate sessions trigger practice advice; three consecutive independent first-attempt successes mark an item as stronger. Immediate retries do not inflate results, and showing a hint counts as assistance even if it is later hidden.

History is stored separately from existing progress, with at most 20 outcomes per item. No raw answers or speech transcripts are stored by this feature. Feedback is deterministic and works offline; it does not call Groq.

Version policy: [docs/VERSIONING.md](docs/VERSIONING.md). Learning-path migration, recap and local-day rules: [docs/LEARNING_PROGRESS.md](docs/LEARNING_PROGRESS.md).

Sentence reconstruction checks:
```sh
swiftc Models.swift SentenceAssembly.swift Tests/SentenceAssemblyTests.swift -o /tmp/adim-assembly && /tmp/adim-assembly
swiftc Models.swift SentenceAssembly.swift LearningPath.swift Store.swift StreakSnapshot.swift Tests/ReconstructionStoreTests.swift -o /tmp/adim-assembly-store && /tmp/adim-assembly-store
```
