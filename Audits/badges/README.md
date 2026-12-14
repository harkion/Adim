# Başarılarım illustration brief

[Contact sheet](board.png) · [All 74 existing IDs, scopes, art keys, ribbons and criteria](mapping.tsv)

The sheet is a concept using existing portraits, system symbols and drawn shapes. Each ribbon shows the first milestone. The values alongside it show every variant. Keep the Turkish course heading visible. Show the course name with individual awards outside that context. The same artwork serves both courses. Shared awards stay separate.

| Batch | Key | Badges | Illustration direction |
|---|---|---:|---|
| Characters | lessons | 12 | Filiz with a pencil and open notebook |
| Characters | stories | 10 | Katya peeking over an illustrated book |
| Characters | cards | 10 | Misket reaching for a pair of cards |
| Characters | speech | 10 | John in his café apron with a small speech wave |
| Topics | recaps | 10 | Check seal between laurel branches |
| Topics | levels | 12 | Compass needle with level on the ribbon |
| Garden | streak | 4 | Unfolding green sprout |
| Garden | orchids | 4 | Purple moth orchid with a distinct central lip |
| Time | morning | 1 | Songbird on a sunlit branch |
| Time | night | 1 | Owl under a crescent moon |

Start with Filiz, Misket, the orchid and the owl. Review each at 44 and 108 points before producing the remaining six. Preserve the [cast](../../CHARACTER_GUIDE.md). Use separate transparent subject, accent, frame and ribbon layers. Render text, numbers and earned state natively. Keep art free of baked-in text, flags and locks. Later motion can animate a paw, petals or wings independently.

Rebuild from the canonical repository root on macOS with SwiftUI and AppKit.

```sh
swiftc Models.swift LearningPath.swift Audits/badges/Board.swift -o /tmp/adimBoard && /tmp/adimBoard
```

The renderer checks complete ID coverage against the live catalogue. It is outside app targets. No new asset downloads.

## Integrated collection · 14 December 2026

All ten badge subjects are bundled under Assets.xcassets/badge-*.imageset. Four are the pilot originals. Katya, John, the laurel, compass, sprout and robin were generated with OpenAI imagegen using board.png and pilot/preview.png as references. Subjects are flat transparent PNGs. SwiftUI draws the frame, sun or moon and milestone label separately. No third-party assets or runtime downloads.

[Size comparison](collection.jpg) shows all ten at 108 and 44 points. [Collapsed list](list.jpg) and [expanded lesson group](expanded.jpg) show the actual components with four seeded completions on an isolated iPad Air simulator. The expanded group was forced open in the test copy. Production rows use 86 points. Both simulator builds and Tests/check.sh passed including all 74 ID, key and ribbon mappings. Physical device, VoiceOver and accessibility text size checks remain open. Motion is deferred.
