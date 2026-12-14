#!/bin/bash
set -euo pipefail
out=${1:?Provide an output directory}
mkdir -p "$out"
out=$(cd "$out" && pwd)
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
swiftc -module-cache-path "$work/cache" Models.swift LearningPath.swift Audits/StoryMedia.swift -o "$work/media"
"$work/media" "$out"
