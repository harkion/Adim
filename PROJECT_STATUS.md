# Adım project status

16 December 2026 · [Development rules](AGENTS.md) · [Verification guide](docs/VERIFICATION.md) · [Earlier roadmap](docs/superpowers/plans/2026-12-14-adim-roadmap.md)

## What success looks like

Watch a Turkish-speaking adult beginner use Adım. Record what she can do and where she asks for help. These are goals to assess with her.

| Goal | Observable sign |
|---|---|
| Independent completion | She finishes a topic and finds the next step without someone guiding her. |
| Natural speech | She can pause, restart and say a useful phrase at a comfortable pace while meaning-changing errors still receive feedback. |
| Delayed recall | Days later she produces the phrase before seeing an answer or hint. |
| Voluntary continuation | At a clear stopping point she chooses another activity on her own. |
| Enjoyment of returning | She comes back by choice and can describe what she enjoyed. |

## Current evidence

- The [A1 curriculum](docs/A1_DEPTH.md) has 46 topics and 353 lessons per course in Dutch and English. Lessons lead to a required story and a six-question recap. Five independent first answers must be correct. [Progress rules](docs/LEARNING_PROGRESS.md) keep course evidence separate and share practice days and garden growth.
- The [15 December narration inventory](Audits/story-narration/README.md) records 276 bundled clips per course, including hidden listening prompts. Listening credit requires completed playback.
- The [14 December Apple Speech pilot](Audits/speaking/README.md) exercised permission denial and recovery with injected transcripts on an iPad simulator. Real recognition accuracy, interruptions and a responsiveness warning still need device checks. The [isolated comparison](Audits/speaking/lab/README.md) remains on hold.
- [Optional recall challenges](RELEASE_NOTES.md) already support writing and listening practice. The learner outcomes above remain unverified.

The [16 December speaking follow-up](Audits/speaking/2026-12-16.md) aligns ranked recognition results, handles uncertain names and accepts whole euro prices. Four simulator UI tests passed with controlled inputs. Real microphone accuracy remains open. Use the [design reviewer](.codex/agents/adim-design.toml) for independent interface reviews.

## Priorities and open decisions

**Speaking comes first.** Compare short and long prompts in both languages on the intended iPad with consent. Record aggregate false rejections, false acceptances, retries and feedback time. Check natural pauses, interruptions and immediate writing fallback without speaking credit.

| Backlog | Next step |
|---|---|
| iPhone audit | Tap through lessons, stories, recaps and recovery on a small screen with large text and the keyboard open. Record blocked actions. |
| Tabs | Wait for Mum’s feedback on which destinations she uses before changing navigation. |
| Radio | Prototype listening practice with optional effects that never mask speech. Check replay and interruptions. |
| Spaced review | Revisit difficult phrases after a delay and record the first unaided response separately from retries. |
| Garden | Review the 24-flower proposal. Let a tap reveal earned history. Play the unlock animation once per award, respect Reduce Motion and preserve existing plants. |
| Guided conversation | Try a short everyday exchange with optional Turkish help and a writing fallback. |
| Visual library and motion | Inventory reusable art and rights. Follow the [motion and sound proposal](docs/MOTION_SOUND.md) and check accessibility. |
| Sync | Define offline behavior, conflict handling and recovery across devices before implementing sync. Protect existing saves and avoid duplicate rewards. |

Backlog entries are proposals. Update this page when priorities, evidence or decisions change. Link dated reports and keep device checks open until exercised.
