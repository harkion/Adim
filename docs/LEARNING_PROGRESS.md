# Learning path and motivation rules

## Topics and migration

A1 uses explicit semantic topic membership, with stable lesson IDs. Higher levels keep each existing thematic lesson as a topic. The grouping is navigation, not a claim of CEFR completeness. Tests require every A1 lesson to have an explicit topic and every lesson to appear exactly once.

The additive `topicProgress.v1` record preserves all completed lessons and topics with evidence of prior work in completion, recorded lesson skills or phrase history. Historical completion is not recorded as a recap pass. First topic per language/level is open; later topics open after the preceding recap, except for preserved started topics. English and Dutch retain separate access and evidence. A topic not represented in old data cannot be inferred as started.

## Recaps

Six questions sample taught unit phrases across reading, listening and writing. At least five correct, independent first answers pass; help excludes an answer from that count. Each question is submitted once. A failed round offers relevant lessons and an unlimited retry. Retrying within the same open recap retains the history session, so it cannot inflate separate-session evidence. A new deliberate visit starts a new session, consistent with existing practice behavior.

Audio completion is required for unaided listening. A non-audio replacement uses writing and never records listening credit. Recap success is an app progression threshold, not educational validation or mastery certification. Recaps do not add a qualifying daily practice day: the approved daily rule remains completing a lesson or lesson review.

## Days, orchid and achievements

Practice days retain the existing local calendar year-month-day keys. Completing a lesson/review inserts today's key into a set, shared across languages. Same-date repeats do not add growth. Midnight is a new local date; DST does not require 24 elapsed hours. A timezone change uses the new local date for future activity; saved keys are never moved or erased. Crossing back to an already-recorded date does not count twice; crossing to a different local date can count. Foreground, calendar-day and timezone notifications refresh the dashboard.

Orchid stages use lifetime distinct qualifying days: 0 small leaves, 3 larger leaves, 7 stem, 14 buds, 21 first blossom, 30 full orchid. Missing days never remove growth. Streak remains consecutive local practice dates (yesterday's streak remains available until today ends).

Completion feedback occurs only when that completion adds a new day or achievement. Opening screens or relaunching cannot replay it. Historical days seed the current flower without celebrating past milestones. Reduce Motion and the animation preference suppress growth animation; navigation never waits for it.

Achievements are first lesson, 10 distinct lessons and first recap per language, plus a shared three-day streak. IDs are awarded once in `motivation.v1`. Historical completion supports an award but has no invented earned date; known recap dates are retained. No new analytics, recording storage, services or dependencies are introduced.
