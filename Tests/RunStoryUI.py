# Run from project root, pointing at a disposable project copy.
from pathlib import Path
import sys
dest = Path(sys.argv[1])
assert dest.resolve() != Path.cwd()
def patch(file, changes, suffix=''):
    src = Path(file).read_text()
    for key, value in changes.items():
        assert src.count(key)==1, key
        src = src.replace(key,value)
    (dest/file).write_text(src+suffix)
patch('AdimApp.swift',{
'LearningStore()':'LearningStore(defaults: Probe.defaults)',
'onboarded = false':'onboarded = true',
'RootView().environmentObject':'RootView().defaultAppStorage(Probe.defaults).environmentObject',
'$0.environmentObject(store).environment':'$0.defaultAppStorage(Probe.defaults).environmentObject(store).environment',
'.task { await StudyReminderSchedule.restore() }':'.task { await Probe.run(store) }',
'Label("Hikâyeye geç · " + story.title, systemImage: "book.fill")\n                            }.buttonStyle(PrimaryButton())':'Label("Hikâyeye geç · " + story.title, systemImage: "book.fill")\n                            }.buttonStyle(Drive(PrimaryButton(), "story " + unit.id, nextRecap == nil && nextStory == nil))',
'Label("Devam et · Konu tekrarı", systemImage: "checkmark.seal") }.buttonStyle(PrimaryButton())':'Label("Devam et · Konu tekrarı", systemImage: "checkmark.seal") }.buttonStyle(Drive(PrimaryButton(), "recap " + unit.id, nextStory == nil && nextRecap == nil))'
},Path('Tests/StoryUI.swift.fixture').read_text())
p='PrimaryButton()'
s='SecondaryButton()'
def drive(n,condition='true',style=p):
    return '.buttonStyle(Drive('+style+', "'+n+'", '+condition+'))'
def replaceStyle(line,n,condition='true',style=p):
    return {line+'.buttonStyle('+style+')':line+drive(n,condition,style)}
patch('LearningPathViews.swift',{
**replaceStyle('Button("Bitir") { dismiss() }','finish'),
**replaceStyle('Button("Derslere dön") { dismiss() }','return','session.round.passed'),
**replaceStyle('Button("Kontrol et", action: submit)','check \\(session.round.index)'),
**replaceStyle('Button("Şu an dinleyemiyorum · yazarak dene") { speech.stop(); session.round.substituted = true; session.answer = "" }','sub \\(session.round.index)','true',s),
'.buttonStyle(SecondaryButton()).accessibilityAddTraits(session.answer':drive('choose \\(session.round.index)','q.skill != .listening && choice == q.phrase.turkish && session.answer.isEmpty',s)+'.accessibilityAddTraits(session.answer',
'.onSubmit(submit)':'.onSubmit(submit).task(id: session.round.index) { if session.answer.isEmpty { Probe.log("type " + String(session.round.index)); $session.answer.wrappedValue = q.phrase.target } }',
'store.finishRecap(session.round, unit: unit) }\n                            }.buttonStyle(PrimaryButton())':'store.finishRecap(session.round, unit: unit) }\n                            }'+drive('advance \\(session.round.index)','session.correct'),
**replaceStyle('Button(answer) { state.answers.append(answer); persist() }','answer','answer == options[correct - 1]',s),
'store.recordPracticeDay()\n                }.buttonStyle(PrimaryButton())':'store.recordPracticeDay()\n                }'+drive('complete'),
'.buttonStyle(SecondaryButton(fill: selected ? Palette.peach : nil))':drive('pair \\(tile.id)','story.words.first(where: { !game.matched.contains($0.id) })?.id == tile.concept && tile.picture == !game.selected.isEmpty','SecondaryButton(fill: selected ? Palette.peach : nil)'),
'UserDefaults.standard.bool(forKey: key)':'Probe.defaults.bool(forKey: key)',
'UserDefaults.standard.set(true, forKey: key)':'Probe.defaults.set(true, forKey: key)'
})
f=dest/'LearningPathViews.swift'
f.write_text(f.read_text().replace('action: advance).buttonStyle(PrimaryButton())','action: advance)'+drive('line \\(state.index)')))
patch('SentenceAssemblyView.swift',{
**replaceStyle('Button("Devam et") { speech.stop(); onContinue() }','bank done'),
**replaceStyle('Button("Kontrol et", action: check)','bank check','round.selected.count == round.tokens.count'),
**replaceStyle('Button("Şu an dinleyemiyorum · okuyarak kur") { speech.stop(); round.useReadingAlternative() }','read','!round.readingAlternative',s),
'.buttonStyle(SecondaryButton()).disabled(round.selected.contains(id)':drive('word \\(id)','round.readingAlternative && round.selected.count == id',s)+'.disabled(round.selected.contains(id)'
})
# Follow the bank when a second row pushes lazy word tiles below the viewport.
f.write_text(f.read_text().replace('.onChange(of: state.index, initial: true)', '''
            .onChange(of: state.bank?.selected.count) { _, count in
                if count != nil { proxy.scrollTo("end", anchor: .bottom) }
            }
            .onChange(of: state.index, initial: true)'''))
