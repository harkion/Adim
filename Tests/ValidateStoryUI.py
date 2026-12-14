"""Validate the simulator event trace, including exact recap order and transitions."""
from pathlib import Path
import sys

trace = Path(sys.argv[1]).read_text().splitlines()
assert trace.pop() == "DONE"
courses = []
for locale in ("en-GB", "nl-NL"):
    units = []
    for _ in range(46):
        start = trace.pop(0)
        prefix = "START " + locale + ":A1:"
        assert start.startswith(prefix), start
        unit = start.removeprefix("START ")
        units.append(start.removeprefix(prefix))
        assert trace.pop(0) == "story " + unit
        steps = trace[:trace.index("complete")]
        del trace[:len(steps)]
        assert steps.count("read") == (0 if "--listening" in sys.argv else 1), unit
        for action in ["answer", "bank check", "bank done"]:
            assert steps.count(action) == 1, (unit, action)
        words = [x for x in steps if x.startswith("word ")]
        assert words and words == [f"word {i}" for i in range(len(words))]
        pairs = [x for x in steps if x.startswith("pair ")]
        assert len(pairs) >= 6 and len(set(pairs)) == len(pairs)
        assert [x.removesuffix(":word") + ":picture" for x in pairs[::2]] == pairs[1::2]
        expected = ["complete", "finish", "recap " + unit]
        for n in range(6):
            if n % 3 == 1:
                expected.append(f"sub {n}")
            expected += [f"choose {n}" if n % 3 == 0 else f"type {n}", f"check {n}", f"advance {n}"]
        expected += ["return", "PASS " + unit]
        assert trace[:len(expected)] == expected, (unit, trace[:len(expected)])
        del trace[:len(expected)]
    assert len(set(units)) == 46
    courses.append(units)
assert courses[0] == courses[1] and not trace
baseline = Path(__file__).with_name("A1Topics.txt").read_text().splitlines()
assert courses[0] == baseline, "Review A1 topic identity and order"
print("92 story routes, 552 ordered recap advances, both course endings passed")
