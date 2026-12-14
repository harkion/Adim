"""Instrument a disposable simulator copy only. Log timings without dialogue or learner data."""
from pathlib import Path
import sys
dest = Path(sys.argv[1]).resolve()
assert dest != Path.cwd() and (dest / 'AdimApp.swift').exists()
def patch(file, changes):
    source = Path(file).read_text()
    for before, after in changes:
        assert source.count(before) == 1, before
        source = source.replace(before, after)
    (dest / file).write_text(source)
patch("AdimApp.swift", [
    ("@main struct AdimApp: App {", '@main struct AdimApp: App {\n    init() { UserDefaults.standard.set(false, forKey: "storyPilot") }'),
    ("RootView().environmentObject(store)", "AudioSample().environmentObject(store)"),
    (".task { await StudyReminderSchedule.restore() }", ""),
    ("enum Palette {", """
struct AudioSample: View {
    @EnvironmentObject var store: LearningStore
    @Environment(\\.scenePhase) var phase
    @State var index = 0
    var body: some View {
        Group {
            if index < 2 && phase == .active {
                StoryPresentation(story: ReadingStory(store.topicUnits.first {
                    $0.language == (index == 0 ? .dutch : .english) && $0.level == .a1
                }!)!).id(index)
            }
        }.task(id: phase) {
            guard phase == .active else { return }
            for i in 1...2 {
                do { try await Task.sleep(for: .seconds(24)) } catch { return }
                index = i
            }
        }
    }
}
enum Palette {""")])
patch("LearningPathViews.swift", [
    ('Button("Devam et", action: advance).buttonStyle(PrimaryButton())\n        }\n    }\n}\n\nstruct FirstEncounter', '''Button("Devam et", action: advance).buttonStyle(PrimaryButton())
                .task(id: state.index) {
                    for _ in 0..<200 {
                        do { try await Task.sleep(for: .milliseconds(50)) } catch { return }
                        if speech.playbackCompleted { advance(); return }
                    }
                    speech.sample("TIMEOUT " + (speech.message ?? "no error"))
                }
        }
    }
}

struct FirstEncounter''')])
patch("SpeechService.swift", [
    ("    func speakStory(", '''    private var requested = 0.0
    func sample(_ value: String) {
        let path = URL.documentsDirectory.appendingPathComponent("audio-test.txt")
        let prior = (try? String(contentsOf: path, encoding: .utf8)) ?? ""
        try! (prior + value + "\\n").write(to: path, atomically: true, encoding: .utf8)
    }
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance) {
        let now = ProcessInfo.processInfo.systemUptime
        let name = utterance.voice?.name ?? "?"
        Task { @MainActor in self.sample("START " + name + " " + String(now - self.requested)) }
    }
    func speakStory('''),
    ('        play(SpeechText.parts(text, locale: language.rawValue), rateMultiplier: slower ? 0.40 : 1, speaker: speaker)', '''        requested = ProcessInfo.processInfo.systemUptime
        sample(language.rawValue + " " + speaker)
        play(SpeechText.parts(text, locale: language.rawValue), rateMultiplier: slower ? 0.40 : 1, speaker: speaker)'''),
    ('if self.pendingUtterances.isEmpty { self.playbackCompleted', 'if self.pendingUtterances.isEmpty { self.sample("FINISH"); self.playbackCompleted')])
