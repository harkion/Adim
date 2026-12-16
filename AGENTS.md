# Developing Adım

Start with [project status](PROJECT_STATUS.md) for learner goals, evidence, priorities and open decisions. Check each change against independent completion, natural speech, delayed recall, voluntary continuation and enjoyment of returning.

## Parallel work and handoff

For independent work, use parallel agents with separate file ownership and explicit acceptance checks. Agree on shared interfaces before editing. Each agent reports changes, evidence and unresolved risks. The lead integrates changes, checks the combined result and owns shared status edits. Keep dependent work sequential.

When behavior, priorities, decisions or verification change, update [project status](PROJECT_STATUS.md) in the same handoff. Date the evidence, link the detailed report and identify the next unresolved check. Keep proposals separate from implemented behavior.

## Design review

Use [adim_design](.codex/agents/adim-design.toml) for independent review of changes to learner-facing screens, feedback, motion or artwork. When a named agent is unavailable, give a read-only reviewer the same role file or apply it directly. Review only the skills relevant to the change. Verify findings before applying them and rerun affected tests.

## Project checks

Read [the verification guide](docs/VERIFICATION.md) for the flows you change. Start with `git status --short`, inspect existing code and tests, and preserve unrelated edits. This directory holds the canonical Adim.xcodeproj. Keep the outer project working when changing shared source membership. Follow [versioning](docs/VERSIONING.md).

Before design or content changes, consult the [brand guide](docs/BRAND.md). Before adopting external packages, models or assets, consult the [tool review](docs/TOOL_REVIEW.md). The [roadmap](docs/superpowers/plans/2026-12-14-adim-roadmap.md) records proposals, not authorization to implement them.

## Security and reuse

Use [ECC guidance](docs/ECC.md) selectively when available. For authentication, microphone, storage, network or provider changes, review data flows and add focused failure tests. Keep secrets server-side and out of logs. Review plugin hooks and package selectors as text before running new tooling. Record scope and any unverified live behavior.

For motion or sound work, consult the [reusable toolkit proposal](docs/MOTION_SOUND.md). Keep generic components independent of Adım, verify redistribution rights per asset, and give speech and accessibility preferences priority.

## Protect the learner

- Design for a Turkish-speaking adult beginner. Keep controls readable, give one clear next action and make recovery visible. Use Turkish guidance, course-language dialogue and text plus symbols for status. Keep essential interactions available without dragging or animation.
- Preserve IDs, saved progress, started topics and existing passes. Keep Dutch and English evidence separate. Share practice days and garden growth. Test old saves as well as a fresh start.
- For A1, verify lessons → required story → Konu tekrarı → next topic or course ending. Keep the 5/6 independent first-answer rule, unlimited retries and no double scoring. Never infer a recap pass from historical lesson completion.
- Keep translations on demand. Hide answers during assessment. Track help, retries and substitutions. Word selection is not unaided spelling. Only completed audio can support listening credit. A denied microphone must offer writing immediately without speaking credit.
- For new content, check both courses, Turkish translations, matching cards and useful visual cues together. Preserve original character identities and use offline content for required steps.

## Before handoff

For bug fixes, reproduce the failure and add a regression check where practical. Run focused tests during development. For changes to learning behavior, content, persistence or releases, run `./Tests/check.sh` on macOS and the relevant simulator checks in the guide. Scale verification to the change. Documentation alone needs link and command checks.

Report the paths actually exercised, failures and remaining device checks. Distinguish source inspection, local tests, simulator control activation, XCUITest taps and physical hardware. Never present an old trace as a new run. Keep test hooks and test data out of production builds. Never reset learner data for testing.
