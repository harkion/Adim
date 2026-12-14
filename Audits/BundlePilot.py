"""Bundle reviewed WAVs and the exact StoryMedia export they were generated from."""
import csv, json, pathlib, sys, wave

source = pathlib.Path(sys.argv[1])
assets = pathlib.Path("Assets.xcassets")
def bundle(name, filename, data):
    dest = assets / (name + ".dataset")
    dest.mkdir(exist_ok=True)
    (dest / filename).write_bytes(data)
    descriptor = {"data": [{"idiom": "universal", "filename": filename}],
                  "info": {"version": 1, "author": "xcode"}}
    (dest / "Contents.json").write_text(json.dumps(descriptor, indent=2) + "\n")

manifest = []
for r in csv.DictReader((source / "story-voices.tsv").open(), delimiter="\t"):
    topic = r["topic"].split(":")[-1]
    if topic not in ("introductions", "needs"):
        continue
    stem = f'{r["language"][:2]}-{topic}-{r["turn"]}'
    path = source / (stem + ".wav")
    with wave.open(str(path)) as clip:
        assert (clip.getnchannels(), clip.getframerate(), clip.getsampwidth()) == (1, 22050, 2)
        assert 0.35 < clip.getnframes()/22050 < 10
    assert r["supertonic3_voice"]
    r["asset"] = "story-" + stem
    manifest.append(r)
assert len({r["asset"] for r in manifest}) == len(manifest) == 24
for r in manifest:
    file = r["asset"][6:] + ".wav"
    bundle(r["asset"], file, (source / file).read_bytes())
bundle("story-pilot", "clips.json", json.dumps(manifest, ensure_ascii=False, indent=2).encode())
