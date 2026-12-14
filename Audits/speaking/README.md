# Stage 1 • Apple Speech pilot

14 December 2026. No third-party SDK, voice upload destination or analytics added. Existing Apple recognition can use a network service. The input meter displays amplitude, not accuracy or a target volume.

The baseline failed the “I'm John” case. Tests/check.sh passed including 13 spoken transcript cases, five timing cases and 22 gateway tests. The iPad Pro 11-inch M5 simulator passed TapAudit/testDeniedMicrophone and TapAudit/testSpeakingRecovery twice. To repeat, generate a fresh copy using Tests/PrepareSessionTwo.py and run these two TapAudit tests sequentially. The denial test uses the simulator permission dialog. The other injects a meter level and final transcripts (empty, wrong, correct) in a single-step lesson for each language. Screenshots are from the first pass. The second pass included interruption handling and guarded shutdown. The canonical build then launched successfully.

Both runs logged an AVAudioSession main-thread responsiveness warning around successful feedback. Explicit session activation and deactivation are already on a serial queue. Profile the remaining warning on device. These tests do not measure real microphone accuracy, verify system interruptions or prove that speech has improved on hardware.

## Compare on the intended iPad

Use consented practice and aggregate counts only. Avoid resetting progress or downgrading an existing installation. Use separate test data for the baseline and pilot. Keep the device, room, network and speaker the same. Use normal speaking volume. Try each prompt three times per build, including one natural pause.

| Course | Short | Longer | Deliberate contrast |
|---|---|---|---|
| English | Hello | I am John. I live here too. | I do not live here. |
| Dutch | Hallo | Ik ben John. Ik woon hier ook. | Ik woon hier niet. |

Use equivalent available lesson prompts when needed. For each build count correct speech rejected, changed meanings accepted, retries, missing first words and time to feedback. Compare denied access, quiet input, headphones, incoming interruption, offline use and manual finish. Verify partial speech and silence earn no credit and fallback records assisted writing. Do not retain recordings or verbatim personal transcripts.

If capture clips speech, review Silero VAD. If audio is complete but transcripts are unreliable, review multilingual WhisperKit. Benchmark one change at a time after the artifact checks in docs/TOOL_REVIEW.md. Reject any regression on changed meaning.
