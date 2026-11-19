"""Validate planning links, source integrity and documented cohort counts."""
from pathlib import Path
import ast
import hashlib
import json
import re

ROOT=Path(__file__).resolve().parents[1]
PLANNING=ROOT/'planning'

def digest(path):
    h=hashlib.sha256()
    with path.open('rb') as f:
        for chunk in iter(lambda: f.read(1024*1024),b''): h.update(chunk)
    return h.hexdigest()

checks=[]
def check(label,condition):
    checks.append({'check':label,'passed':bool(condition)})

for rel in ['PROJECT_PLAN.md','REQUIREMENTS_AND_RUBRIC.md','planning/README.md']:
    path=ROOT/rel
    content=path.read_text()
    check('nonempty '+rel,len(content)>500)
    for target in re.findall(r'\]\(([^)]+)\)',content):
        if target.startswith(('https://','http://','#')): continue
        target=target.split('#')[0]
        check('local link '+rel+' -> '+target,(path.parent/target).exists())

manifest=json.loads((PLANNING/'sources/course_sources_manifest.json').read_text())
check('pinned course revision',manifest['commit']['id']=='4176f439cfe6223508469ff9404164304148d250')
for item in manifest['files']:
    check('course source hash '+item['path'],digest(ROOT/item['local_path'])==item['sha256'])
inputs=json.loads((PLANNING/'sources/input_manifest.json').read_text())
for item in inputs['files']:
    path=ROOT/item['path']
    check('input hash '+item['path'],path.stat().st_size==item['bytes'] and digest(path)==item['sha256'])
for entry in inputs['zip_entries']:
    check('ZIP matches '+entry['name'],entry['matches_existing'])
profile=json.loads((PLANNING/'sources/dataset_profile.json').read_text())
check('dataset dimensions',(profile['rows'],profile['columns'])==(49191,172))
check('unique IDs',profile['unique_response_ids']==49191 and profile['duplicate_response_ids']==0)
expected={'current_users':26469,'current_users_trust':26126,'M1_current_users_with_experience':25852,'M2_current_users_determinate_with_experience':20028,'paired_sentiment_trust':33265,'paired_sentiment_trust_without_unsure':32536,'paired_trust_threat':32722,'current_users_paired_sentiment_trust':26102,'current_users_paired_sentiment_trust_without_unsure':25814,'current_users_paired_trust_threat':25857,'M2_allthreat_current_users_with_experience':25590}
for key,value in expected.items(): check('cohort '+key,profile['planning_cohorts'][key]==value)
plan=(ROOT/'PROJECT_PLAN.md').read_text()
for value in [49191,33720,*expected.values()]:
    check('plan documents count '+str(value),format(value,',') in plan)
for item in ['fig01_ai_use.png','fig02_sentiment_trust.png','fig03_use_trust.png','fig04_trust_threat.png','M2_allthreat','MainBranch 变成常数','2026-12-03','archive.zip']:
    check('plan coverage '+item,item in plan)
annotations=json.loads((PLANNING/'sources/pdf_annotations.json').read_text())
check('writeup three pages',annotations['pages']==3)
check('writeup annotation description',all(x['Subtype']=='/Link' and x['Contents']=='' for x in annotations['annotations']))
for n in [1,2,3]: check('PDF preview page '+str(n),(PLANNING/f'pdf_preview/dataset_writeup-{n}.png').is_file())
for path in [PLANNING/'collect_evidence.py',Path(__file__)]:
    ast.parse(path.read_text()); check('Python parses '+path.name,True)
failed=[x for x in checks if not x['passed']]
report={'scope':'planning artifacts only; no Docker, Makefile, report rendering or formal model implementation tested','passed':len(checks)-len(failed),'failed':len(failed),'checks':checks}
(PLANNING/'validation.json').write_text(json.dumps(report,ensure_ascii=False,indent=2))
print(json.dumps({k:v for k,v in report.items() if k!='checks'},ensure_ascii=False))
if failed:
    print(json.dumps(failed,ensure_ascii=False,indent=2))
    raise SystemExit(1)
