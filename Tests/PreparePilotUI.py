"""After RunStoryUI.py, limit the disposable driver to the four narrated routes."""
import sys
from pathlib import Path
dest = Path(sys.argv[1]).resolve()
assert dest != Path.cwd()
def patch(file, before, after):
    path = dest / file
    text = path.read_text()
    assert text.count(before) == 1, before
    path.write_text(text.replace(before, after))
patch("AdimApp.swift", "in course.enumerated()", "in course.prefix(2).enumerated()")
patch("SentenceAssemblyView.swift", 'round.readingAlternative && round.selected.count == id', 'speech.playbackCompleted && round.selected.count == id')
patch("SentenceAssemblyView.swift", '"read", !round.readingAlternative', '"read", false')
