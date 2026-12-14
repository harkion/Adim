#!/bin/bash
# Local regression checks. Simulator and hardware verification are separate.
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
run_suite() {
    local suite=$1
    shift
    echo "Running $suite"
    swiftc -module-cache-path "$work/cache" "$@" "Tests/$suite.swift" -o "$work/$suite"
    if [[ "$suite" == AchievementTests ]]; then cp curriculum.json "$work/"; fi
    "$work/$suite" curriculum.json
}
shared=(Models.swift LearningPath.swift SentenceAssembly.swift Store.swift StreakSnapshot.swift)
python3 Tests/StoryTranslations.py
run_suite CoreTests Models.swift OfflineTeacher.swift Tests/ChallengeChecks.swift
run_suite ProgressionTests Models.swift LearningPath.swift
swiftc -module-cache-path "$work/cache" Models.swift LearningPath.swift Audits/StoryMedia.swift -o "$work/media"
"$work/media" "$work"
python3 Tests/StoryMedia.py "$work/story-voices.tsv"
run_suite SentenceAssemblyTests Models.swift SentenceAssembly.swift
run_suite StreakTests StreakSnapshot.swift
for suite in ChallengeStoreTests RedesignStoreTests ReconstructionStoreTests GardenTests GardenStoreTests ExtraPracticeTests AchievementTests CharacterRenameTests; do
    run_suite "$suite" "${shared[@]}"
done
python3 -B -m unittest discover -s Tests -p 'test_server.py'
echo "Local checks passed. Simulator and device checks are separate."
