"""Cross-check shipped recordings against the current Swift curriculum export."""
from array import array
from collections import Counter
import csv
import hashlib
import json
from pathlib import Path
import sys
import wave

assets = Path("Assets.xcassets")
clips = json.loads((assets / "story-pilot.dataset/clips.json").read_text())
with open(sys.argv[1]) as source:
    rows = list(csv.DictReader(source, delimiter="\t"))
for row in rows:
    key = row["topic"].split(":")[-1]
    row["asset"] = f'story-{row["language"][:2]}-{key}-{row["turn"]}'
assert clips == rows, "Story script or voice changed. Review and rebundle affected clips."
assert len({r["asset"] for r in rows}) == len(rows) == 552
assert Counter(r["language"] for r in rows) == {"nl-NL": 276, "en-GB": 276}
topics = Counter(r["topic"] for r in rows)
assert len(topics) == 92
assert Counter(r["topic"] for r in rows if r["kind"] == "listening") == dict.fromkeys(topics, 1)
fingerprints = Path("Audits/story-narration/sha256.txt").read_text().splitlines()
expected = {path: digest for digest, path in (line.split() for line in fingerprints)}
assert len(expected) == len(rows)
for row in rows:
    folder = assets / (row["asset"] + ".dataset")
    file = row["asset"][6:] + ".wav"
    assert json.loads((folder / "Contents.json").read_text())["data"] == [
        {"idiom": "universal", "filename": file}]
    assert hashlib.sha256((folder / file).read_bytes()).hexdigest() == expected[str(folder / file)], file
    with wave.open(str(folder / file)) as audio:
        assert audio.getparams()[:3] == (1, 2, 22050), file
        n = audio.getnframes()
        data = array("h", audio.readframes(n))
        if sys.byteorder != "little":
            data.byteswap()
        assert len(data) == n and 0.35 < n / 22050 < 10, file
        assert 500 < max(map(abs, data)) < 32767, file
print("552 story recordings match the curriculum and pass PCM checks")
