# Follow-up audit — 25 October 2026

Canonical project: Git-tracked `Adim.xcodeproj` beside this report's parent directory and README. Local compatibility project: `../Adim.xcodeproj`, sharing the same source folder, outside Git. Neither was deleted. Its source-membership and 0.2.0/2 correction is preserved by `docs/outer-project-redesign.patch`.

| Significant requirement | Status | Evidence and limitation |
|---|---|---|
| Learning-first Home, secondary overview/characters, readable lesson actions | Implemented and verified in sampled simulator flows | Source diff; 24 October portrait/landscape/max-text captures in REDESIGN_VERIFICATION.md. Physical-device usability pending. |
| Semantic units, 5/6 independent first answers, started-topic migration, language isolation | Implemented and verified | Fresh ProgressionTests and RedesignStoreTests; earlier 5/6 simulator pass/unlock. Scores are not validated proficiency measures. |
| Existing harder practice and history | Implemented and verified by automated checks | Fresh Core/ChallengeChecks and ChallengeStoreTests. No new physical speech test. |
| Playback completion, transcript/fallback evidence in normal lessons and recaps | Implemented; additional verification needed | Build, source and prior simulator flow. Guided lessons show text while audio plays: listening-practice counts should not be interpreted as independent listening. Other review paths need stage-two inspection. |
| Normal/slow controls | Implemented but audible difference unverified | 0.75 rate multiplier exists; no duration comparison in earlier verification. Stage two will measure it. |
| Card pronunciation | Incomplete/bug | Embedded matching stops speech without speaking the selected word; standalone success sound may cut off speech. Stage two. |
| Completion layout and combined growth feedback | Implemented; motion verification needed | Earlier actual completion screenshot and relaunch. No captured milestone animation. |
| Orchid, weekly activity, basic achievements | Implemented with limitations | Fresh date/dedup/persistence tests. User reports cramped leaves/pot; flower caps at day 30. Collection and special challenges do not yet exist. |
| Settings version/notes and behavior | Implemented; partial runtime verification | Built 0.2.0/2, settings animation preference tested across relaunch; other controls source-preserved. App still forces light appearance. |
| Widget | Existing streak widget only | New flower widget was outside previous scope; implement in stage three. |
| Stories, listening word bank, illustrated achievement detail, ElevenLabs | Missing/new scope | Guided sentence construction exists, but no dedicated listening word-bank mode or story pilot. |

Fresh validation: all five README Swift executables passed (core/challenge, challenge store, progression, redesign store, streak). Outer app+embedded widget build/run passed (`build_run_sim_2026-10-25T00-27-17-355Z_pid4544_717bca10.log`); canonical app+widget build passed (`build_sim_2026-10-25T00-27-33-142Z_pid4544_11cb5fba.log`), zero reported warnings/errors. Simulator and automated results do not establish physical-device verification.

## Preservation commits
- 507a483: completed-playback API and course-specific A1 guidance. Core checks; fresh complete app builds validate integration.
- 9a545cf: semantic units, recap scoring, migration, orchid/award persistence and tests. Progression/store/streak suites passed. Shared models/store kept together.
- 86daf50: dependent screens, recap UI, listening UI, orchid UI, Settings and 0.2.0/2 metadata. Shared view types and styles require these changes together for buildable integration. Both project builds passed.
- Documentation commit: verification evidence, screenshots, version/progress rules and reproducible outer-project patch. Documentation-only, diff check and patch reverse-check.

No push, history rewrite, progress reset or new release distribution.
