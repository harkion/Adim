"""Read the Swift-exported inventory; produce a conservative, traceable coverage audit."""
import json,re,csv
from pathlib import Path
ROOT=Path(__file__).parent
data=json.loads((ROOT/'vocabulary-inventory.json').read_text())
levels=['A1','A2','B1','B2','C1','C2']
def tokens(s): return re.findall(r"[^\W\d_]+(?:['’][^\W\d_]+)?|\d+",s.lower())
grammar={
'en-GB':set("a an the i you he she it we they me him her us them my your his its our their myself yourself itself this that these those who whom whose which what where when why how am is are was were be been being have has had having do does did can could cannot will would shall should must may might and or but so if because although though as than then either neither both not no yes only also too very more most less much many any some all each every another other same such to of from in into on at by with without under over above below between among through across against before after during until since for out off up down there here".split()),
'nl-NL':set("de het een ik jij je u hij zij ze wij we jullie mij me jou hem haar ons hen hun mijn jouw uw zijn onze dit dat deze die wie wat waar wanneer waarom hoe welke welk ben bent is zijn was waren wees worden wordt heb hebt heeft hebben had hadden kan kun kunt kunnen kon mag mogen moet moeten zou zullen zal wil willen en of maar want omdat hoewel als dan dus zowel zowel niet geen wel ook nog al er daar hier te om tot van naar uit in op aan bij met zonder onder boven over tussen naast tegen tegenover voor na voordat zodra door sinds terwijl beide allebei andere meer minder veel zo zover ervan waarmee".split())}
# Explicit equivalences only; avoid naive Dutch suffix stripping.
aliases={
'en-GB':dict(apples='apple',tickets='ticket',trains='train',minutes='minute',seconds='second',euros='euro',years='year',pages='page',neighbours='neighbour',visitors='visitor',lessons='lesson',points='point',conclusions='conclusion',differences='difference',findings='finding',assumptions='assumption',perspectives='perspective',effects='effect',figures='figure',objects='object',costs='cost',goes='go',went='go',going='go',arrived='arrive',visited='visit',raining='rain',works='work',takes='take',comes='come',calls='call',makes='make',leaves='leave',holds='hold',appears='appear',seems='seem',suggests='suggest',supports='support',saves='save',hangs='hang',playing='play',cycling='cycle',drawing='draw',sleeps='sleep'),
'nl-NL':dict(appels='appel',kaartjes='kaartje',minuten='minuut',seconden='seconde',buren='buur',lessen='les',punten='punt',conclusies='conclusie',verschillen='verschil',perspectieven='perspectief',cijfers='cijfer',aannames='aanname',bevindingen='bevinding',dingen='ding',treinen='trein',blauw='blauw',rode='rood',gele='geel',groene='groen',werkt='werken',werk='werken',lees='lezen',zie='zien',eet='eten',drink='drinken',kook='koken',koop='kopen',slaapt='slapen',slaap='slapen',shirt='shirt',sofa='sofa')}
aliases['en-GB'].update(plays='play', sees='see', working='work', books='book', lies='lie', stands='stand', give='give')
aliases['nl-NL'].update(begrijp='begrijpen',bel='bellen',draag='dragen',ga='gaan',gaat='gaan',geef='geven',hangt='hangen',komt='komen',kost='kosten',ligt='liggen',maak='maken',maakt='maken',neem='nemen',regent='regenen',schrijf='schrijven',snijd='snijden',speelt='spelen',tel='tellen',vertrekt='vertrekken',woon='wonen',ziet='zien',zoek='zoeken',staat='staan',boeken='boek',sofa='bank')
aliases['nl-NL']["pagina's"]='pagina'
aliases['en-GB']['o’clock']="o'clock"
aliases['en-GB']['don’t']="don't"
aliases['en-GB'].update(reading='read',days='day',reads='read',writes='write',sick='ill',gray='grey')
aliases['nl-NL'].update(rijd='rijden',belt='bellen',leest='lezen',schrijft='schrijven',kom='komen',dagen='dag',antwoord='antwoorden',begin='beginnen',betaal='betalen',denk='denken',gebruik='gebruiken',help='helpen',leer='leren',luister='luisteren',sluit='sluiten',spreek='spreken',vertel='vertellen',vind='vinden',wacht='wachten',weet='weten',zeg='zeggen')
def lemma(w,lang): return aliases[lang].get(w,w)
articles={'en-GB':{'the','a','an'},'nl-NL':{'de','het','een'}}
cards={}
for lang in grammar:
 cards[lang]={}
 for c in data['cards']:
  ts=tokens(c[lang])
  if len(ts)>1 and ts[0] in articles[lang]:ts=ts[1:]
  # A phrase card is not evidence that every component is explicitly introduced.
  if len(ts)==1: cards[lang].setdefault(lemma(ts[0],lang),[]).append(c)
# Reviewed teaching evidence: these forms are explicitly explained in the linked
# foundation lesson. They are not relabelled as standalone flashcards.
context_coverage=json.loads((ROOT.parent/'Content/a1-context-coverage.json').read_text())
rows=[]
for l in data['lessons']:
 lang=l['language'];seen={}
 for p in l['phrases']:
  for sentence in [p['target']]+p['alternatives']:
   for w in tokens(sentence):
    key=lemma(w,lang)
    # Homographs are resolved only in the reviewed lesson, never globally.
    if lang=='nl-NL' and l['id'].endswith('-foundation-daily-actions-3'):
     key={'was':'wassen','open':'openen'}.get(w,key)
    if lang=='nl-NL' and l['id'].endswith('-foundation-transport-actions') and w=='reis':
     key='reizen'
    if key in {'ayşe','eren','misket','filiz','amsterdam','turkey','turkije','english','nederlands'}:category='name/language label'
    elif key.isdigit():category='number'
    elif w in grammar[lang] or w in {"don't", "don’t", "o’clock", "o'clock", "'s"}:category='grammar/function word'
    else:category='vocabulary'
    entry=seen.setdefault(key,dict(forms=set(),examples=set(),category=category))
    entry['forms'].add(w);entry['examples'].add(sentence)
 for word,e in seen.items():
  hits=cards[lang].get(word,[])
  if lang=='en-GB' and word=='second':
   ordinal=l['id'].endswith('-foundation-numbers-order')
   hits=[c for c in hits if (c['id']=='foundation-second-ordinal')==ordinal]
  phrase_hits=[]
  for c in data['cards']:
   ts=tokens(c[lang])
   if len(ts)>1 and ts[0] in articles[lang]: ts=ts[1:]
   if len(ts)>1 and word in [lemma(t,lang) for t in ts]:
    phrase_hits.append(c)
  taught_group=context_coverage.get(lang,{}).get(word)
  taught_lesson=lang+'-foundation-'+taught_group if taught_group else ''
  if taught_lesson:
   assert any(x['id']==taught_lesson for x in data['lessons']), taught_lesson
  if hits:
   earliest=min(levels.index(c['level']) for c in hits)
   status='covered at same/earlier level' if earliest<=levels.index(l['level']) else 'card introduced later'
  elif taught_lesson and l['level']=='A1':
   status='introduced in context; no standalone card required'
  elif phrase_hits and e['category']!='grammar/function word':
   status='component of existing phrase card: review in context'
   hits=phrase_hits
  elif e['category']=='number':status='numeric form: manual check'
  elif e['category']=='name/language label':status='label: no object card required'
  else:status='no standalone card'
  rows.append(dict(language=lang,level=l['level'],lesson_id=l['id'],lesson_title=l['title'],word=word,forms=', '.join(sorted(e['forms'])),category=e['category'],status=status,introduced_in=taught_lesson,card_ids=', '.join(c['id'] for c in hits),card_levels=', '.join(sorted(set(c['level'] for c in hits))),examples=' | '.join(sorted(e['examples']))))
with (ROOT/'lesson-word-coverage.csv').open('w') as f:
 writer=csv.DictWriter(f,fieldnames=list(rows[0]));writer.writeheader();writer.writerows(rows)
out=['# Lesson-to-flashcard vocabulary audit — 17 October 2026','',
'## Scope and interpretation','',
f"Audited all {len(data['lessons'])} runtime lessons (base curriculum plus generated A1 lessons), target sentences and accepted alternative answers, against {sum(c['standalone'] for c in data['cards'])} standalone card concepts plus lesson-only cards. Both languages are checked independently.",
'',
'This is a coverage audit, not a claim that every missing token needs a photo card. Grammar needs explicit examples, contrast cards or diagrams. Existing tips sometimes explain a word; a missing card does not mean it has never been mentioned.',
'',
'Articles are removed from noun-card labels for matching, but are still audited as grammar. A multiword card does not automatically cover each component. Explicit plural/inflection aliases are used; remaining Dutch conjugations and English forms are listed as observed candidates, not falsely claimed to be distinct dictionary words. Proper names and numeric forms are retained in the CSV for inspection, not counted as missing vocabulary. Numeric cards may use written-out forms.',
'',
'The CSV is the complete per-lesson trace, including covered words, later-level cards, actual forms and example sentences. Tables below list missing standalone-card candidates once per language/level, with every affected lesson. Level means where the app currently uses the word, not an externally validated CEFR assignment.',
'',
'## Main findings','',
'- All existing A1 card concepts being linked to lessons does **not** imply that all words in those lessons have cards.',
'- Sugar/suiker, bill/rekening and without/zonder now have A1 cards. The first foundation lessons introduce selected pronouns, be/have, requests and locations.',
'- Pronouns, auxiliaries, articles, prepositions and connecting words need a separate introduction sequence. Do not equate an object picture with grammar instruction.',
'- The A1 gap batch is implemented with introductory lessons. Context-only grammatical forms have explicit teaching links in the CSV and below; these are not claimed as standalone cards. A2–C2 remain separate follow-up work.',
'',
'## Coverage summary','',
'| Language | Level | Lessons | Missing vocabulary candidates | Missing grammar forms | Later-level card words |',
'|---|---|---:|---:|---:|---:|']
for lang in grammar:
 for level in levels:
  group=[r for r in rows if r['language']==lang and r['level']==level]
  count=lambda category:len({r['word'] for r in group if r['status']=='no standalone card' and r['category']==category})
  out.append(f"| {lang} | {level} | {len({r['lesson_id'] for r in group})} | {count('vocabulary')} | {count('grammar/function word')} | {len({r['word'] for r in group if r['status']=='card introduced later'})} |")
for lang in grammar:
 for level in levels:
  out+=['',f'## {lang} · {level}','']
  for category in ['vocabulary','grammar/function word']:
   out += [f'### Missing {category}','', '| Word / observed forms | Lessons | Example |','|---|---|---|']
   group={}
   for r in rows:
    if r['language']==lang and r['level']==level and r['status']=='no standalone card' and r['category']==category:group.setdefault(r['word'],[]).append(r)
   for w,rs in sorted(group.items()):
    forms=', '.join(sorted(set(r['forms'] for r in rs)))
    titles='; '.join(sorted(set(r['lesson_title'] for r in rs)))
    ex=rs[0]['examples'].split(' | ')[0]
    out.append(f"| {forms} | {titles} | {ex.replace('|','/')} |")
   if not group:out.append('| None | — | — |')
  contextual={r['word']:r['introduced_in'] for r in rows if r['language']==lang and r['level']==level and r['status']=='introduced in context; no standalone card required'}
  if contextual:
   out+=['','### Explicitly introduced in context (not standalone cards)','']
   for word,lesson_id in sorted(contextual.items()):out.append(f"- **{word}** — {lesson_id}")
  components=[r for r in rows if r['language']==lang and r['level']==level and r['status']=='component of existing phrase card: review in context']
  if components:
   out+=['','### Components of existing phrase cards — verify meaning in context','']
   for r in components:out.append(f"- **{r['forms']}** — {r['lesson_title']}; existing cards: {r['card_ids']}. Not counted as a confirmed missing vocabulary item.")
  later=[r for r in rows if r['language']==lang and r['level']==level and r['status']=='card introduced later']
  if later:
   out+=['','### Already a card, but introduced later','']
   for r in later:out.append(f"- **{r['word']}** — {r['lesson_title']}; card level {r['card_levels']}.")
(ROOT/'MISSING_LESSON_VOCABULARY.md').write_text('\n'.join(out)+'\n')
print('\n'.join(out[out.index('## Coverage summary'):out.index('## en-GB · A1')]))
