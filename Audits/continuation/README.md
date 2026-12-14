# Stage 3 · 14 December 2026

Both simulator project builds and Tests/check.sh passed. The existing introductions, needs and daily scripts already connect Katya, John, Filiz and Misket. The same six dialogue turns, Turkish reveals, vocabulary, questions, IDs and saved positions are retained. The preview questions do not supply the assessed answers.

## Simulator evidence

Use fresh project copies as in [the story driver](../story-ui/README.md). Isolate bundle IDs and widget groups in each copy. Use the normal driver on iPad Air 11-inch M4. For the second copy use Tests/RunContinuationUI.py instead of Tests/RunStoryUI.py on iPad Air 13-inch M4. Launch once without arguments, copy Documents/continuation.log to practice.log, launch again with --guided and copy the new log to guided.log. Both use a fresh defaults suite per process.

The pilot seeds all but two lessons, opens Home’s lesson button and simulates lesson completion inside each mounted lesson view. It disables Home’s story button so both continuation buttons must work. Each course reaches the fourth topic in both modes. The separate screenshot run paused the driver on the last lesson. The full driver seeds all lessons and starts each story on Home. Both drive mounted SwiftUI controls with reading and writing alternatives. These checks do not test physical taps, lesson internals, audio, VoiceOver or an actual iPad.

From the Git root run

```sh
python3 Tests/ValidateContinuation.py Audits/continuation/{practice,guided}.log
python3 Tests/ValidateStoryUI.py Audits/continuation/ui92.log
```

Revert 4eaccf3 to remove the UI and routing changes. No save migration is needed.

The fresh ui92.log passed all 92 routes, 552 ordered advances and both endings. Both ordered ID lists matched the 46 topic keys. The additional 12 pilot routes passed separately.
