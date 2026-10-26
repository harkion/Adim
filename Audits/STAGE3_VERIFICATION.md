# Stage 3 — garden and widget (26 October 2026)

## Implemented
- Fixed 30-day collection cycles; first orchid retains the legacy milestones. Later plants use seed/sprout/leaves/stem/buds/bloom/full at cycle days 1/3/7/14/21/26/30.
- At totals 30/37/40/60/100: one finished; one plus day-7 leaves; one plus day-10 leaves; two finished; three plus day-10 leaves.
- Garden records use existing UserDefaults persistence and existing qualifying practice-day records. Both courses share growth; skill evidence remains separate. Same-day completions do not add growth.
- Existing completed orchids backfill without invented dates. No historical celebration replay.
- Optional challenges count only after joining: 3 local days Monday–Sunday, 12 in a calendar month. Once per period, permanent awards; five flowers rotate predictably and return. Currently lessons/reviews qualify. Story completion will be connected in stage 5.
- Original native Canvas drawings, shared with the existing widget. App and widget source membership preserved in both projects. Compatibility patch: docs/outer-project-garden.patch, applied after prior patches; reverse check passed.
- Existing widget uses the shared GardenProgress arithmetic, shows the current plant, and links to adim://garden. No new extension. Existing App Group and midnight timeline retained.

## Evidence
- GardenTests passed: approved totals, migration, opt-in, duplicates, Monday/week/month rollover, DST and Codable persistence.
- GardenStoreTests passed: preserved saved progress, actual store relaunch, shared English/Dutch daily deduplication, permanent collection, opt-in persistence, no invented learning evidence.
- RedesignStoreTests passed again: migration, recap gates/dates, awards, language isolation.
- Canonical app/widget build and simulator launch: build_run_sim_2026-10-26T00-22-08-174Z_pid34690_1a74fea4.log, zero warnings/errors.
- Outer app/widget build: build_sim_2026-10-26T00-22-50-262Z_pid34690_eb533878.log, zero warnings/errors.
- garden-stage3/native-flower-gallery.jpg is a simulator rendering of actual native drawings in a temporary gallery, not the generated concept sheet. All stages and five special flowers inspected at gallery scale.
- garden-stage3/progress-landscape.jpg shows actual progress UI. Leaf/pot layering inspected at the current leaf stage.
- garden-stage3/native-growth-preview.mp4 records the native drawing animation in the temporary gallery. It is NOT evidence of an earned completion event, award deduplication through UI, Reduce Motion behavior, or physical-device motion quality.
- Reproduction fixture Tests/GardenPreview.swift.fixture is excluded from targets. Temporarily append it to GardenDrawing.swift and route a DEBUG-only launch flag to GardenPreviewGallery; build with SWIFT_ACTIVE_COMPILATION_CONDITIONS=DEBUG. All temporary app hooks removed after capture.

## Still needs verification / follow-up
- Actual small/medium/tinted widget rendering, tap deep link and midnight refresh on simulator/device.
- Completion-event animation, Reduce Motion and animation preference; gallery capture only demonstrates drawing motion.
- Garden portrait/larger text/VoiceOver interaction, every stage at widget scale.
- Story qualification in stage 5, coordinated challenge-reward feedback in stage 4.
- Main collection currently repeats purple orchids. Additional orchid colors remain optional polish.
- Calendar records preserve local date labels; timezone changes do not rewrite historical days. Full travel/timezone runtime testing remains pending.

These rewards measure practice activity, not language mastery.
