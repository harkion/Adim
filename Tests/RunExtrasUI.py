"""Generate only in a disposable copy. Use the existing mounted-control driver."""
from pathlib import Path
import subprocess
import sys

dest = Path(sys.argv[1]).resolve()
assert dest != Path.cwd() and (dest / 'Adim.xcodeproj').exists()
subprocess.run([sys.executable, 'Tests/RunStoryUI.py', str(dest)], check=True)
app = dest / 'AdimApp.swift'
s = app.read_text()
start = s.index('        for language in [LearningLanguage.english, .dutch]')
end = s.index('        log("DONE")', start)
s = s[:start] + '''        for language in [LearningLanguage.english, .dutch] {
            store.language = language
            store.finish(store.currentUnits[0].lessons[0])
            store.finish(store.currentUnits[0].lessons[1])
            precondition(store.extras(on: Date())?.remaining == [.cards, .sentence])
            log("START " + language.rawValue)
            guard !ProcessInfo.processInfo.arguments.contains("--preview") else { return }
            for _ in 0..<300 {
                try? await Task.sleep(for: .milliseconds(100))
                if store.extras(on: Date()) == nil { break }
            }
            guard last == "bank done", store.extras(on: Date()) == nil,
                  store.progress.practiceDays.count == 1, store.topicProgress.passed.isEmpty else {
                log("FAIL"); return
            }
            log("PASS " + language.rawValue)
            try? await Task.sleep(for: .seconds(1))
        }
''' + s[end:]
key = '}.buttonStyle(SecondaryButton())\n                        }\n                        Button("Bugünlük bu kadar")'
assert s.count(key) == 1
s = s.replace(key, '''}.buttonStyle(Drive(SecondaryButton(), activity.rawValue,
                                !ProcessInfo.processInfo.arguments.contains("--preview") && selection == nil && activity == plan.remaining.first))
                        }
                        Button("Bugünlük bu kadar")''')
app.write_text(s.replace('ui92.log', 'extra.log').replace('milliseconds(30)', 'milliseconds(400)'))
s = Path('Flashcards.swift').read_text()
for old, new in [
    ('studying = false }.buttonStyle(PrimaryButton())', 'studying = false }.buttonStyle(Drive(PrimaryButton(), "begin", true))'),
    ('}.buttonStyle(.plain)\n                                .disabled(game.matched', '''}.buttonStyle(Drive(ProbePlain(), "pair \\(tile.id)", probeReady(tile)))
                                .disabled(game.matched'''),
    ('} else { onContinue() }\n                    }.buttonStyle(PrimaryButton())','} else { onContinue() }\n                    }.buttonStyle(Drive(PrimaryButton(), "matched", true))')]:
    assert s.count(old) == 1, old
    s = s.replace(old, new)
s += '''
extension LessonMatchingStep {
    private func probeReady(_ tile: PictureMatch.Tile) -> Bool {
        let next = currentWords.first { !game.matched.contains($0.id) }
        return next?.id == tile.concept && tile.picture == !game.selected.isEmpty
    }
}
'''
# Keep the instrumented grid small enough for Swift's type checker.
start = s.index('                            Button {\n                                let match = game.choose(tile.id)')
end = s.index('\n                        }', start)
gridButton = s[start:end]
s = s[:start] + '                            probeTile(tile, word)' + s[end:]
s += '''
extension LessonMatchingStep {
    private func probeTile(_ tile: PictureMatch.Tile, _ word: PictureWord) -> some View {
''' + gridButton + '''
    }
}
'''
s += '''
private struct ProbePlain: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View { configuration.label }
}
'''
(dest / 'Flashcards.swift').write_text(s)
