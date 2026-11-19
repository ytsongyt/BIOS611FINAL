"""Read-only research collection for the BIOS611 final-project plan.
Run with --online to refresh pinned public course sources. All outputs stay in planning/.
"""
import argparse
import csv
import hashlib
import json
import zipfile
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime
from pathlib import Path
from urllib.parse import quote
from urllib.request import urlopen
from zoneinfo import ZoneInfo
from pypdf import PdfReader
import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'planning'
BASE = 'https://gitlab.com/api/v4/projects/85480392'

def get_json(url):
    with urlopen(url, timeout=40) as response:
        return json.load(response)

def sha256(path):
    h = hashlib.sha256()
    with path.open('rb') as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b''):
            h.update(chunk)
    return h.hexdigest()

def course_sources():
    commit = get_json(BASE + '/repository/commits/main')
    revision = commit['id']
    paths = [
        'project/rubric.md', 'README.md',
        '01-course-orientation-and-setup/01-start.md',
        '12-project-organization/01-start.md',
        '12-project-organization/02-accuracy.md',
        '12-project-organization/04-a_readme.md',
        '12-project-organization/06-data.md',
        '12-project-organization/09-docker_file.md',
        '12-project-organization/10-homework.md',
        'my-project/README.md', 'my-project/Dockerfile',
        'my-project/Makefile', 'my-project/report.Rmd',
        'my-project/Makefile.md', 'my-project/Dockerfile.md',
        '13-regression-and-classification/05_classify.md',
        '13-regression-and-classification/06_motivate_log.md',
        '13-regression-and-classification/07_example.md',
        '13-regression-and-classification/09_roc.md',
        '13-regression-and-classification/14_cross_validation.md',
    ]
    def download(path):
        url = BASE + '/repository/files/' + quote(path, safe='') + '/raw?ref=' + revision
        with urlopen(url, timeout=40) as response:
            data = response.read()
        local = OUT / 'sources' / 'outer-planets' / path
        local.parent.mkdir(parents=True, exist_ok=True)
        local.write_bytes(data)
        return {'path': path, 'local_path': str(local.relative_to(ROOT)),
                'url': 'https://gitlab.com/vincent-toups/outer-planets/-/blob/' + revision + '/' + path,
                'sha256': hashlib.sha256(data).hexdigest()}
    with ThreadPoolExecutor(max_workers=4) as pool:
        files = list(pool.map(download, paths))
    manifest = {'retrieved_at': datetime.now(ZoneInfo('America/New_York')).isoformat(),
                'commit': {k: commit.get(k) for k in ['id','committed_date','title','web_url']},
                'files': files}
    (OUT / 'sources' / 'course_sources_manifest.json').write_text(json.dumps(manifest, indent=2), encoding='utf-8')
    print('COURSE COMMIT', revision, commit['committed_date'], commit['title'])
    print((OUT / 'sources' / 'outer-planets/project/rubric.md').read_text())

def pdf_sources():
    path = ROOT / 'annotated-DATASET_WRITEUP.pdf'
    reader = PdfReader(path)
    pages, annotations = [], []
    for i, page in enumerate(reader.pages, 1):
        pages.append('## Page ' + str(i) + '\n\n' + (page.extract_text() or '').replace('\x00', '•'))
        for item in page.get('/Annots', []):
            obj = item.get_object()
            annotations.append({'page': i, **{key[1:]: str(obj.get(key, '')) for key in ['/Subtype','/Contents','/T','/Subj','/Rect']}})
    (OUT / 'sources/dataset_writeup_text.md').write_text('\n\n'.join(pages), encoding='utf-8')
    tool = PdfReader(ROOT / 'archive/2025_Developer_Survey_Tool.pdf')
    selected = [6, 17, 48, 49]
    (OUT / 'sources/survey_tool_selected_pages.md').write_text('\n\n'.join('## Page ' + str(n) + '\n\n' + (tool.pages[n-1].extract_text() or '') for n in selected), encoding='utf-8')
    (OUT / 'sources/pdf_annotations.json').write_text(json.dumps({'source_sha256': sha256(path),'pages': len(reader.pages),'annotations': annotations}, ensure_ascii=False, indent=2), encoding='utf-8')

def data_profile():
    path = ROOT / 'archive/survey_results_public.csv'
    df = pd.read_csv(path, na_values=['NA'], low_memory=False)
    columns = ['ResponseId','MainBranch','Age','EdLevel','Employment','WorkExp','YearsCode','YearsCodePro','DevType','Country','AISelect','AISent','AIAcc','AIComplex','AIFrustration','AIThreat','AIExplain','ConvertedCompYearly']
    profile = {'source_sha256': sha256(path), 'rows':len(df), 'columns':len(df.columns),
               'unique_response_ids': int(df.ResponseId.nunique()),
               'duplicate_response_ids':int(df.ResponseId.duplicated().sum()),
               'schema_columns':{}, 'counts':{}, 'ai_missing_by_use':{}, 'pairwise_nonmissing':{}}
    for col in columns:
        if col not in df: continue
        s=df[col]
        profile['schema_columns'][col] = {'dtype':str(s.dtype),'nonmissing':int(s.notna().sum()),'missing_pct':round(float(s.isna().mean()*100),2),'distinct_nonmissing':int(s.nunique())}
        if col not in ['AIExplain','ResponseId','ConvertedCompYearly','Employment'] and s.nunique()<=200:
            profile['counts'][col] = {str(k):int(v) for k,v in s.value_counts(dropna=False).items()}
        if col in ['WorkExp','YearsCode','YearsCodePro','ConvertedCompYearly']:
            numeric=pd.to_numeric(s,errors='coerce')
            profile['schema_columns'][col]['numeric_quantiles']={str(k):float(v) for k,v in numeric.quantile([0,.25,.5,.75,.95,.99,1]).items()}
    for use, g in df.groupby('AISelect', dropna=False):
        profile['ai_missing_by_use'][str(use)]={'n':len(g),**{col:int(g[col].notna().sum()) for col in ['AISent','AIAcc','AIComplex','AIThreat','WorkExp']}}
    for cols in [['AISent','AIAcc'],['AISelect','AIAcc'],['AIAcc','AIThreat'],['AISelect','AIAcc','AIThreat','WorkExp'],['AISelect','AIAcc','AIThreat','YearsCode','Age','MainBranch']]:
        profile['pairwise_nonmissing']['+'.join(cols)]=int(df[cols].notna().all(axis=1).sum())
    schema=pd.read_csv(ROOT/'archive/survey_results_schema.csv',keep_default_na=False)
    profile['question_text'] = schema[schema['qname'].isin(columns)].to_dict(orient='records')
    users = df.AISelect.str.startswith('Yes,', na=False)
    profile['planning_cohorts'] = {
        'current_users': int(users.sum()),
        'current_users_trust': int((users & df.AIAcc.notna()).sum()),
        'current_users_paired_sentiment_trust': int((users & df.AISent.notna() & df.AIAcc.notna()).sum()),
        'current_users_paired_sentiment_trust_without_unsure': int((users & df.AISent.notna() & df.AIAcc.notna() & df.AISent.ne('Unsure')).sum()),
        'current_users_paired_trust_threat': int((users & df.AIAcc.notna() & df.AIThreat.notna()).sum()),
        'M2_allthreat_current_users_with_experience': int((users & df.AIAcc.notna() & df.AIThreat.isin(['Yes', 'No', "I'm not sure"]) & df.YearsCode.between(0,100) & df.YearsCode.mod(1).eq(0) & df.MainBranch.notna()).sum()),
        'M1_current_users_with_experience': int((users & df.AIAcc.notna() & df.YearsCode.notna()).sum()),
        'M2_current_users_determinate_with_experience': int((users & df.AIAcc.notna() & df.AIThreat.isin(['Yes','No']) & df.YearsCode.notna()).sum()),
        'paired_sentiment_trust': int((df.AISent.notna() & df.AIAcc.notna()).sum()),
        'paired_sentiment_trust_without_unsure': int((df.AISent.notna() & df.AIAcc.notna() & df.AISent.ne('Unsure')).sum()),
        'paired_trust_threat': int((df.AIAcc.notna() & df.AIThreat.notna()).sum()),
    }
    source_files = [ROOT/'archive.zip', ROOT/'annotated-DATASET_WRITEUP.pdf', *sorted((ROOT/'archive').glob('*'))]
    source_manifest = {'files': [{'path': str(path.relative_to(ROOT)), 'bytes': path.stat().st_size, 'sha256': sha256(path)} for path in source_files if path.is_file()], 'zip_entries': []}
    with zipfile.ZipFile(ROOT/'archive.zip') as zipped:
        for info in zipped.infolist():
            entry_hash = hashlib.sha256(zipped.read(info)).hexdigest()
            local = ROOT/'archive'/info.filename
            source_manifest['zip_entries'].append({'name': info.filename, 'bytes': info.file_size, 'sha256': entry_hash, 'matches_existing': local.is_file() and sha256(local)==entry_hash})
    (OUT/'sources/input_manifest.json').write_text(json.dumps(source_manifest, indent=2), encoding='utf-8')
    (OUT/'sources/dataset_profile.json').write_text(json.dumps(profile,ensure_ascii=False,indent=2),encoding='utf-8')
    print('DATA PROFILE',json.dumps({k:v for k,v in profile.items() if k not in ['counts','question_text']},ensure_ascii=False,indent=2))
    print('AI COUNTS',json.dumps({k:v for k,v in profile['counts'].items() if k in ['AISelect','AISent','AIAcc','AIThreat']},ensure_ascii=False,indent=2))
    print('QUESTION TEXT',json.dumps(profile['question_text'],ensure_ascii=False,indent=2))

if __name__ == '__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('--online',action='store_true')
    args=parser.parse_args()
    OUT.mkdir(exist_ok=True)
    if args.online: course_sources()
    pdf_sources()
    data_profile()
