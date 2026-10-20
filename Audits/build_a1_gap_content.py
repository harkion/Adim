"""Generate the reviewed bilingual gap groups embedded in Models.swift."""
from pathlib import Path
import json
root=Path(__file__).resolve().parent.parent
rows=[line.split('|') for line in (root/'Content/a1-gap-lessons.tsv').read_text().splitlines() if line and not line.startswith('#')]
assert all(len(r)==10 for r in rows)
groups={}
for gid,title,ident,tr,nl,en,dutch,english,translation,tip in rows:
 groups.setdefault((gid,title),[]).append((ident,tr,nl,en,tr,dutch,english,translation,tip))
assert all(3 <= len(es) <= 4 for es in groups.values())
q=lambda value:json.dumps(value,ensure_ascii=False)
code=['// BEGIN GENERATED A1 GAP GROUPS','extension A1Foundations {','    static let gapGroups: [Group] = [']
for (gid,title),entries in groups.items():
 code.append('        Group(id: '+q(gid)+', title: '+q(title)+', entries: [')
 for row in entries:code.append('            Entry('+', '.join(k+': '+q(v) for k,v in zip(['id','tr','nl','en','face','dutch','english','translation','tip'],row))+'),')
 code.append('        ]),')
code+=['    ]','}','// END GENERATED A1 GAP GROUPS']
p=root/'Models.swift';s=p.read_text()
start=s.find('// BEGIN GENERATED A1 GAP GROUPS')
if start>=0:s=s[:start]+s[s.index('// END GENERATED A1 GAP GROUPS',start)+len('// END GENERATED A1 GAP GROUPS'):]
p.write_text(s.rstrip()+'\n\n'+'\n'.join(code)+'\n')
print(len(rows),'teaching entries;',len(groups),'groups per language')
