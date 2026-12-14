# Story narration and illustration review

Run `bash Audits/media.sh /tmp/adim-media` from the Git root after a curriculum edit. It exports only bundled lesson and story material. It never reads learner data or calls a provider.

- story-voices.tsv contains speaker, locale, turn, text and assessment kind for 552 clips across both courses. The supertonic3_voice column follows the [selected casts](../CHARACTER_GUIDE.md). Blank cells indicate unassigned guest roles. Reuse an approved recording only when text, speaker, locale, model, voice and generation settings still match. Keep hidden lines in the listening player with its completion gate.
- lesson-visuals.tsv contains the current cue for each A1 phrase. Of 2,126 rows, 136 reference illustrations and 1,990 use text. The 133 newest lessons per language account for 798 text rows. These numbers count phrase uses across languages, not unique pictures or matching card assets.
- Review concrete objects and situations first. Retain explicit text when a picture would suggest a different meaning. Review each new illustration at lesson and card sizes, record source, usage rights and Turkish description, then bundle or publish an approved version. Never retrieve arbitrary image search results during a lesson.

## Narration checks

In a disposable copy following the story driver setup, run `python3 Tests/StoryAudioProbe.py "$audit"` instead of RunStoryUI.py. Use a fresh test bundle ID and isolated app group. Launch on a simulator and read Documents/audio-test.txt after 48 seconds. The fixture moves to the next dialogue only on playback completion. Production keeps Devam et under learner control.

The iPad Air simulator reported these elapsed seconds between requesting speech and the synthesizer start callback. All six finish callbacks arrived. These measurements do not measure acoustic output or physical iPad latency.

| Language | Katya | John | Katya |
|---|---|---|---|
| Dutch | Ellen 0.265 | Xander 0.027 | Ellen 0.020 |
| English | Karen 0.097 | Daniel 0.014 | Karen 0.022 |

On the learner's iPad start cold and after microphone use. Check first line, Devam et, normal and slow replay, quick replacement, silent question, hidden listening line, interruption, fallback, close and resume. Repeat offline in both languages and record tap-to-audible delay. Confirm character voice choices with installed voices, then turn off automatic reading and try manual replay. No learner audio needs to be saved.

## Possible future worker

Evaluate [Piper](https://github.com/OHF-Voice/piper1-gpl/blob/main/docs/LICENSING.md) on a small sample after engine and individual voice license review. Compare Dutch and English names, questions and slow speech. Generate before distribution. Keep on-device speech as fallback. No engine, external image provider, voice model or Render deployment was added.
