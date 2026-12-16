"""Generate an isolated simulator project for Session 2. Run from repository root."""
from pathlib import Path
import subprocess, sys
d=Path(sys.argv[1])
subprocess.run([sys.executable,'Tests/PrepareTapAudit.py',str(d)], check=True)
def patch(file, changes):
    path=d/file
    s=path.read_text()
    for before,after in changes:
        assert s.count(before)==1, before
        s=s.replace(before,after)
    path.write_text(s)
for file in ["Adim.entitlements", "StreakSnapshot.swift", "AdimWidgets/AdimWidgets.entitlements"]:
    if (d/file).exists():
        patch(file, [("group.com.adim.language", "group.com.adim.audit")])
def append(file,fixture):
    with (d/file).open('a') as out:
        out.write('\n'+Path('Tests/'+fixture+'.swift.fixture').read_text())
append('SpeechService.swift','DeviceSpeechProbe')
append('SpeechService.swift','SessionTwo')
append('TapAudit.swift','SessionTwoTests')
patch('AdimApp.swift',[('.task { await StudyReminderSchedule.restore() }','.task { await SessionTwo.run(store) }')])
# Answer keys are only exposed to XCTest in this disposable copy.
patch('LearningPathViews.swift',[
('.onSubmit(submit)', '.onSubmit(submit).accessibilityIdentifier(q.phrase.target)'),
('.accessibilityAddTraits(session.answer',r'.accessibilityIdentifier(choice == q.phrase.turkish ? "answer-\(session.round.index + 1)" : "wrong").accessibilityAddTraits(session.answer')])
patch('TapAudit.swift',[
('        tap("Kediler")','''        tap("Trenler")
        XCTAssertTrue(app.staticTexts["Bir daha düşün. Tekrar deneyebilirsin."].waitForExistence(timeout: 4))
        shot("wrong")
        tap("Kapat")
        tap("story-en-GB:A1:library")
        XCTAssertTrue(app.staticTexts["Bir daha düşün. Tekrar deneyebilirsin."].waitForExistence(timeout: 4))
        tap("Kediler")'''),
('        tap("You: öne taşı")','''        tap("Bitti")
        tap("Kontrol et")
        XCTAssertTrue(app.staticTexts["Birlikte bakalım. Kelimelerin sırasını değiştirip yeniden deneyebilirsin."].waitForExistence(timeout: 5))
        shot("reorder")
        app.swipeDown(velocity: .slow)
        tap("Sırayı değiştir")
        tap("You: öne taşı")''')])
# The project does not define DEBUG for all simulator builds.
patch('SpeechService.swift',[('#if DEBUG\n/// Explicit developer-only','#if targetEnvironment(simulator)\n/// Explicit developer-only')])
patch('LessonView.swift',[('private var steps: [LessonPracticeStep] { lesson.practiceSteps + replacements }','''private var steps: [LessonPracticeStep] {
        if ProcessInfo.processInfo.arguments.contains("--speaking-only") {
            return [LessonPracticeStep(phraseIndex: 0, skill: .speaking)]
        }
        return lesson.practiceSteps + replacements
    }''')])

# Simulated input drives the real result handler only in this throwaway app.
append('TapAudit.swift','SpeakingPilot')
patch('SpeechService.swift', [
('    func start(language: LearningLanguage, phrase: Phrase) async {','''    private var pilotAttempt = 0
    private var pilotResult: (() -> Void)?
    func start(language: LearningLanguage, phrase: Phrase) async {'''),
('        guard await requestPermissions(), currentID == sessionID else { return }','''        if ProcessInfo.processInfo.arguments.contains("--simulate-results") {
            pilotAttempt += 1
            let alternate = ProcessInfo.processInfo.arguments.contains("--alternate")
            let uncertain = ProcessInfo.processInfo.arguments.contains("--uncertain-name")
            let sample = uncertain ? "I am Alan" : alternate ? "xyz" : pilotAttempt == 1 ? "" : pilotAttempt == 2 ? "xyz" : phrase.target
            let ranked = alternate ? [sample, phrase.target] : [sample]
            isRecording = true
            meter.value = 0.4
            if alternate {
                receive(text: sample, candidates: [sample], final: false, failed: false,
                        currentID: currentID, phrase: phrase, language: language)
                precondition(matchSince == nil)
                receive(text: sample, candidates: ranked, final: false, failed: false,
                        currentID: currentID, phrase: phrase, language: language)
                precondition(matchSince != nil && !finalResultReady)
                receive(text: sample, candidates: [sample], final: false, failed: false,
                        currentID: currentID, phrase: phrase, language: language)
                precondition(matchSince == nil && !finalResultReady)
            }
            pilotResult = { [weak self] in
                self?.receive(text: sample, candidates: ranked, final: true, failed: false,
                              currentID: currentID, phrase: phrase, language: language)
            }
            return
        }
        guard await requestPermissions(), currentID == sessionID else { return }'''),
('        guard isRecording else { return }','''        guard isRecording else { return }
        if let result = pilotResult { pilotResult = nil; result(); return }''')])

# Name uncertainty needs an explicit target independent of lesson shuffling.
patch('LessonView.swift', [('private var phrase: Phrase { lesson.phrases[steps[min(step, total - 1)].phraseIndex] }', '''private var phrase: Phrase {
        if ProcessInfo.processInfo.arguments.contains("--uncertain-name") {
            return Phrase(target: "I am John.", turkish: "Ben John.", tip: "", alternatives: [])
        }
        return lesson.phrases[steps[min(step, total - 1)].phraseIndex]
    }''')])
