from pathlib import Path
src = Path("LearningPath.swift").read_text().split('let storyScripts = """')[1].split('"""')[0]
blocks = src.strip().split("#")[1:]
assert len(blocks) == 46
total = 0
for block in blocks:
    header, *rows = block.splitlines()
    assert sum(line.startswith("!") for line in rows) == 1
    assert sum(line.startswith("?") for line in rows) == 1
    for line in rows:
        if line.startswith("?"):
            continue
        speaker, nl, en, tr = line.split("|")
        assert all(field.strip() for field in (speaker,nl,en,tr)), header
        assert tr not in (nl,en), line
        total += 1
print(len(blocks), "stories per course,", total, "translated lines per course")
