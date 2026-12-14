# Supertonic 3 iPad pilot

At the pilot milestone the app bundled 24 AI-generated mono WAV files in the asset catalog. The two A1 pilots use [the selected casts](../../CHARACTER_GUIDE.md). No runtime model, recording permission, network call or backend change is required for playback. For current coverage see [story media](../../docs/STORY_MEDIA.md). Vocabulary tile taps still use device speech.

[Supertonic 3](https://huggingface.co/Supertone/supertonic-3/tree/3cadd1ee6394adea1bd021217a0e650ede09a323) preset inference used the local audition environment, ten steps and 22,050 Hz output. Course locale selects Dutch or English, with no regional accent guarantee. The story screen identifies synthetic narration. Review the [model license](https://huggingface.co/Supertone/supertonic-3/blob/3cadd1ee6394adea1bd021217a0e650ede09a323/LICENSE) before wider distribution.

For a new batch, export with Audits/media.sh, review each recording against the same TSV, and run python3 Audits/BundleStories.py with the reviewed directory containing story-voices.tsv and WAV files named like nl-needs-4.wav. Turn numbers include the silent question. Never relabel old audio with a changed script. Topic, turn, speaker, language and text must match at runtime.

## Evidence

Both simulator project builds and Tests/check.sh passed. The [playback trace](audio.txt) records asset, slow flag, successful bundled completion and elapsed seconds. All 24 normal plays and four slow listening plays completed, plus Apple fallback and cancellation checks. For a disposable simulator copy append Tests/PilotAudio.swift.fixture to SpeechService.swift and replace just the initial reminder task in AdimApp.swift with a call to await SpeechService.auditPilot(). Inspect Documents/pilot.log.

For the [UI trace](routes.txt), follow the story driver guide, running Tests/PreparePilotUI.py on the copy immediately after Tests/RunStoryUI.py. The four pilot routes seed lesson completion and activate mounted controls. They wait for listening playback before selecting words, use the writing alternative during recap and check the next topic opens. No physical touches or hardware testing are implied.

## iPad

1. Install the current build over the existing app without deleting it. Select Hikâyeler, then İlk merhaba and Küçük bir rica in each course. If already complete, choose Yeniden çalış.
2. Check first playback offline, then Devam et, normal and slow replay, quick replacement, close and resume. Listen closely to Filiz, Katya, Misket and Dutch alsjeblieft. Local transcription varied on these words.
3. Check no transcript appears early, and interrupted audio alone does not unlock listening credit. Complete matching and the recap on an eligible topic.
4. In Ayarlar → Ses ve konuşma switch off İlk iki hikâyede Supertonic seslerini kullan to compare Apple. Enable both character voices and the pilot to restore Supertonic.
