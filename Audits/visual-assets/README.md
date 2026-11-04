# Visual-learning inventory — 4 November 2026

Source audit of all 563 PictureWords concepts, including 517 A1 concepts. Reproduce from the repository root:

```sh
swiftc -module-cache-path /tmp/adim-checks/cache Models.swift Tests/VisualAssetAudit.swift -o /tmp/adim-visual-audit
/tmp/adim-visual-audit "$PWD" > Audits/visual-assets/inventory.tsv
```

The executable loads curriculum.json explicitly (a command-line Bundle.main would otherwise omit bundled lessons), includes foundation/expansion lessons, and checks unique lesson/concept IDs. The TSV contains both language labels, current image/text face, asset file existence, issue and proposed review. Lesson-deck counts count distinct linked lessons across both courses, not actual user frequency or every occurrence of a word in a sentence. All concepts serve both courses; some grammar cues require course-specific review.

## Findings

| Source classification | All levels | A1 |
|---|---:|---:|
| Image file present, no text override | 175 | 129 |
| Explicit text face, no assigned image | 388 | 388 |
| Text overrides an assigned existing image | 0 | 0 |
| Neither text face nor assigned image | 0 | 0 |

This is not 388 missing-file bugs: those cards deliberately render text. It is a substantial visual-learning opportunity, with some intentional symbols and calendar labels worth retaining. No automatic replacement is appropriate for every abstract word. File existence is not proof of good teaching quality or successful runtime loading.

## First representative batch proposed

| Concept | Both-course lesson-deck links | Current cue | Proposed visual |
|---|---:|---|---|
| foundation-bill | 6 | kafe → ödenecek hesap | Eren offering a café receipt beside an empty cup; distinguish bill from money/payment |
| foundation-without | 6 | şeker yok → şekersiz | Matching cups, one with sugar added and one without, using a clear omission symbol |
| foundation-bathroom | 4 | ev → yıkanılan oda | Whole room with shower, basin and towel; avoid a toilet-only cue |
| foundation-kitchen | 4 | ev → yemek hazırlanan oda | Compact kitchen scene with stove, sink and preparation counter |
| foundation-drink | 4 | bir içeceği içmek | Existing character lifting a glass to their mouth; action rather than a glass alone |
| foundation-get-up | 4 | kalkmak | Character moving from bed to standing, with simple directional motion cue |
| foundation-i | 4 | ben | Filiz pointing to herself; compare with you/he/she only after inspecting pronoun context |
| foundation-please | 6 | nazik bir rica | Retain contextual Turkish guidance; a gesture alone cannot unambiguously teach politeness |

Do not bake target-language text into shared artwork. Keep existing concept/artwork identifiers stable. Review a small original illustrated batch before wiring assets or producing a large collection. No new illustrations have been shipped by this audit.

## Actual image inspection (limited sample)

- `card-coffee/image.jpg`: clearly framed cup of black coffee, useful concrete cue; existing photo retained. It does not teach the action “drink”.
- `lesson-photo-kitchen/image.jpg`: recognizable whole kitchen. Possible temporary reuse for foundation-kitchen, but photographic style differs from planned character illustrations. Not currently assigned to that card; this is not an overridden image.
- `lesson-photo-bathroom/image.jpg`: vertically stacked basin and toilet/bidet views. It can suggest toilet fixtures rather than the intended bathing room; prefer a coherent room illustration including a shower. Do not automatically assign it to foundation-bathroom.

All other present images remain unreviewed for visual teaching quality. This audit inspected source/data and three actual image files; it did not test VoiceOver, clipping or card rendering on iPad. Longer one-line text faces use a minimum scale factor and warrant larger-text runtime checks.
