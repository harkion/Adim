"""Instrument a disposable story-driver copy to exercise the lesson cover handoff."""
from pathlib import Path
import subprocess
import sys

dest = Path(sys.argv[1]).resolve()
if dest == Path.cwd() or not (dest / 'Adim.xcodeproj').exists():
    raise SystemExit('Use a disposable project copy')
subprocess.run([sys.executable, 'Tests/RunStoryUI.py', str(dest)], check=True)

def patch(file, before, after):
    path = dest / file
    source = path.read_text()
    assert before in source, before
    path.write_text(source.replace(before, after, 1))

app = 'AdimApp.swift'
patch(app, 'course.enumerated()', 'course.prefix(3).enumerated()')
patch(app, 'for lesson in u.lessons { store.finish(lesson) }',
      'for lesson in u.lessons.dropLast(2) { store.finish(lesson) }')
patch(app, 'ui92.log', 'continuation.log')
patch(app, '@State private var teacherMode = false',
      '@State private var teacherMode = ProcessInfo.processInfo.arguments.contains("--guided")')
patch(app, 'Label("Devam et", systemImage: "arrow.right")\n                                }.buttonStyle(PrimaryButton())',
      'Label("Devam et", systemImage: "arrow.right")\n                                }.buttonStyle(Drive(PrimaryButton(), "enter", Probe.last == "START " + (store.currentUnit?.id ?? "") && selectedLesson == nil))')
# Home must never rescue a failed handoff.
patch(app, 'Drive(PrimaryButton(), "story " + unit.id, nextRecap == nil && nextStory == nil)', 'PrimaryButton()')
for file in ['LessonView.swift', 'GuidedLessonView.swift']:
    patch(file, 'if finished {', '''if !finished {
                Color.clear.frame(height: 0).task {
                guard !finished else { return }
                store.finish(lesson)
                finished = true
                }
            }
            if finished {''')
patch('LearningPathViews.swift', 'proceed(action)\n                dismiss()\n            }.buttonStyle(PrimaryButton())',
      'proceed(action)\n                dismiss()\n            }.buttonStyle(Drive(PrimaryButton(), "continue " + lesson.id, true))')
