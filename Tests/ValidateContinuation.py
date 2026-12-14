"""Check pilot handoffs, including the last two lesson IDs and every recap advance."""
from pathlib import Path
import sys

pairs = {
    "introductions": ("foundation-personal-details", "foundation-contact-details"),
    "needs": ("foundation-communication-2", "foundation-communication-3"),
    "daily": ("foundation-daily-actions-4", "a1-routine"),
}
for path in sys.argv[1:]:
    events = Path(path).read_text().splitlines()
    for locale in ("en-GB", "nl-NL"):
        for key, lessons in pairs.items():
            unit = locale + ":A1:" + key
            prefix = ["START " + unit, "enter"] + ["continue " + locale + "-" + lesson for lesson in lessons]
            end = events.index("PASS " + unit)
            route, events = events[:end], events[end+1:]
            assert route[:4] == prefix, route[:4]
            assert route.count("enter") == 1
            assert sum(x.startswith("continue ") for x in route) == 2
            recap = route.index("recap " + unit)
            assert route[recap-2:recap] == ["complete", "finish"]
            assert [x for x in route if x.startswith("advance ")] == [f"advance {i}" for i in range(6)]
            assert route[-1] == "return"
    assert events == ["DONE"]
    print(path, "six lesson-to-story handoffs passed")
