# Adım character guide

## Story

Filiz is the main teacher and guide. Her friends Katya and John live in the same neighbourhood. John works at a café; Katya enjoys books, swimming and exploring the neighbourhood. Katya’s curious cat Misket supplies everyday examples at home. They learn and practise through small, ordinary scenes, not a story that users must memorise.

## Learner-selected Supertonic 3 voices

The learner chose these casts after comparing the bilingual café recordings. Keep the same speaker IDs for normal and slow playback within each course.

| Course | Cast | Filiz | Katya | John |
|---|---|---|---|---|
| English | A | F1 | F4 | M1 |
| Dutch | B | F3 | F2 | M2 |

The [media export](docs/STORY_MEDIA.md) records these choices for all A1 stories. Apple speech remains available as a fallback. The Dutch preset does not guarantee a Netherlands accent.

## Identity and visual continuity

| Character | Appearance | Role and recurring contexts |
|---|---|---|
| Filiz | Original dark wavy shoulder-length hair, pearl earrings, cream blouse, sage cardigan, book | Main teacher in every mode; explanations, guidance and feedback |
| Katya | Auburn loose bun, gold hoops, rust jacket, cream knit top | Woman on the right in the existing greeting scene; introductions, reading, routines and exploring |
| John | Dark wavy hair, neat beard, white shirt, brown café apron | Man in the existing café scene; food, shopping, time and trips |
| Misket | Orange tabby, green eyes, white chest and paws | Katya’s pet; home, locations and everyday actions |

Katya and John are friends. Do not invent a family/romantic relationship. Other historical illustrations have not all been relabelled as these characters: verify appearance before assigning identity.

## Teaching rules

- Filiz remains the teacher. A guest supports a scene rather than replacing her.
- Teach the word before asking for production; foundations begin with meaning cards.
- Use he/hij for John and she/zij for Katya in unambiguous contexts.
- Dutch zij can be singular or plural. Use zij is versus zij zijn to distinguish the first cards; label these as phrases rather than isolated pronouns.
- We depends on who is speaking; they/them depends on the observer and sentence role. Keep the speaker clear in examples.
- Introduce it through objects, not by assuming a named pet must be called it.
- A portrait is not proof of an action. Keep action meanings as context text unless a corresponding action scene exists.
- Never reuse a character portrait as an unrelated object image.
- Specialties are recurring interests, not exclusive subject assignments.

## Current app integration

- Learn home links to “Filiz ve arkadaşları”.
- Relevant foundation lessons and the café-order lesson show their guest characters with access to the cast page.
- The he and she introduction exercises use John and Katya portraits.
- Filiz retains the existing teacher artwork.
- Nine additional action cards and three lessons per language teach see/read/swim, eat/drink/cook, buy/work/sleep.
- Full A1–C2 audit remediation remains ongoing.

## Generated avatar provenance

Built-in image-generation tool, 17 October 2026. Existing source illustrations were used as visual references. Originals were preserved; generated PNGs with transparency are bundled in Assets.xcassets/character-{ayse,eren,misket}.imageset/avatar.png. Filiz uses Artwork/filiz-teacher.png.

### Katya prompt

Use case: identity-preserve. Create a standalone square avatar of Katya, the auburn-haired woman ON THE RIGHT in the reference, not the dark-haired teacher. Preserve her face, loose bun, gold hoop earrings, rust orange jacket, cream knit top. Friendly front three-quarter bust portrait, whole head and shoulders, centered with margin. Match existing warm hand-painted storybook texture. Transparent background, no text, no other people, no scene. Save the output image and return its local file path.

Reference: Artwork/lesson-greetings.png.

### John prompt

Use case: identity-preserve. Create standalone square avatar of John, the man on the right in the reference café illustration. Preserve dark wavy short hair, neat beard, warm face, white shirt and brown apron. Friendly front three-quarter bust, whole head and shoulders centered with margin, match warm painted storybook texture. Transparent background, no props, no text, no other people. Return saved local image path.

Reference: Artwork/lesson-cafe.png.

### Misket prompt

Use case: illustration-story. New square avatar for Misket, Katya's curious pet cat in a language-learning app. Reference is STYLE ONLY: match its warm detailed painterly storybook brushwork. One friendly orange tabby with white chest and paws, green eyes, seated upright with full ears and tail visible, centered with margin, no clothing or accessories. Transparent background. No humans, no text, no scene. Return saved local image path.

Reference: Artwork/filiz-teacher.png.
