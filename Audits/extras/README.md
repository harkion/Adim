# Stage 4 · 14 December 2026

A lesson or lesson replay makes its supported activities available on Home for the local day. Each course and level remembers its latest lesson ID, finished activity types and dismissal locally. Later lessons refresh the material without reopening finished types. The offer expires at midnight. A stale completion cannot consume the next day’s offer. No historical offers are inferred. Closing an exercise leaves it available to restart. Existing evidence rules apply to submitted answers. No new analytics or external services.

Both simulator builds and Tests/check.sh passed. The focused ExtraPracticeTests also passed after adding an old-save case. Tests cover a local day boundary, repeat, dismissal, language switching, relaunch, unchanged progress and shared widget day arithmetic. No live widget or physical device test.

On an iPad Air 13-inch M4 simulator with isolated bundle and group, sentence.log shows the first bundled lesson in both courses. It has no matching deck. both.log shows the second lesson with three pairs followed by one sentence per course. Home capture uses --preview. To reproduce the second run use the [story driver procedure](../story-ui/README.md) with Tests/RunExtrasUI.py instead of Tests/RunStoryUI.py and read Documents/extra.log. Expect PASS for each language and DONE. The driver seeds two lesson completions, activates mounted buttons and uses the reading alternative. It does not test physical taps, sound, VoiceOver or motivation. No topic gates changed.

Rollback by reverting the UI commit then the store commit. The separate extraPractice.v1 key can remain unused.
