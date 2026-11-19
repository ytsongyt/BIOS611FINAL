"""Fresh-clone and Make recovery acceptance, using only the standard library."""
from pathlib import Path
import subprocess,json,time
ROOT=Path(__file__).resolve().parents[1]
LOG=ROOT/'logs'
LOG.mkdir(exist_ok=True)
CLONE=ROOT/'_repro_check'
results=[]

def command(args,label,cwd=ROOT):
    start=time.monotonic()
    with (LOG/(label+'.log')).open('w') as f:
        p=subprocess.run(args,cwd=cwd,stdout=f,stderr=subprocess.STDOUT)
    results.append({'check':label,'exit_code':p.returncode,'seconds':round(time.monotonic()-start,2)})
    print(label,p.returncode,flush=True)
    if p.returncode:
        raise RuntimeError(label+' failed; see logs/'+label+'.log')

def docker(args,label):
    command(['docker','run','--rm','--platform','linux/amd64','-v',str(CLONE)+':/project','-w','/project','bios611-ai-survey',*args],label)

if not CLONE.exists():
    command(['git','clone','--no-local',str(ROOT),str(CLONE)],'accept_clone')
else:
    remote=subprocess.check_output(['git','-C',str(CLONE),'remote','get-url','origin'],text=True).strip()
    if Path(remote).resolve()!=ROOT: raise RuntimeError('Unexpected existing clone origin')
    command(['git','fetch','origin'],'accept_fetch',CLONE)
    command(['git','merge','--ff-only','origin/analysis/ai-trust'],'accept_update',CLONE)

docker(['make','clean'],'accept_clean')
docker(['make','test'],'accept_fresh_tests')
docker(['make','-j2','all'],'accept_fresh_all')
docker(['make','-q','all'],'accept_fresh_incremental')

fig3=CLONE/'figures/fig03_use_trust.png';before=fig3.stat().st_mtime_ns
docker(['rm','tables/sensitivity_coefficients.csv'],'accept_remove_model_sibling')
docker(['make','-j2','report.pdf'],'accept_missing_model_sibling')
docker(['make','-q','report.pdf'],'accept_missing_sibling_incremental')
if fig3.stat().st_mtime_ns!=before: raise RuntimeError('Unchanged figure unexpectedly rebuilt after sibling-only recovery')

docker(['rm','logs/session_info.txt'],'accept_remove_runtime_record')
docker(['make','check'],'accept_missing_runtime_record')
docker(['make','-q','check'],'accept_runtime_incremental')
if not (CLONE/'logs/session_info.txt').is_file(): raise RuntimeError('Runtime record not restored')

fig2=CLONE/'figures/fig02_sentiment_trust.png';before=fig2.stat().st_mtime_ns
docker(['rm','figures/fig01_ai_use.png'],'accept_remove_figure')
docker(['make','report.pdf'],'accept_missing_figure')
if fig2.stat().st_mtime_ns!=before: raise RuntimeError('Unrelated figure rebuilt')

docker(['touch','config/analysis.R'],'accept_touch_config')
docker(['make','-j2','all'],'accept_changed_config')
docker(['make','-q','all'],'accept_changed_config_incremental')

fig2before=fig2.stat().st_mtime_ns
docker(['touch','scripts/fig01.R'],'accept_touch_one_figure')
docker(['make','-j2','all'],'accept_changed_one_figure')
docker(['make','-q','all'],'accept_final_incremental')
if fig2.stat().st_mtime_ns!=fig2before: raise RuntimeError('Unrelated figure rebuilt after one figure-script change')

for name in ['report.pdf','report.html','RESULTS_SUMMARY_ZH.md']:
    if not (CLONE/name).is_file(): raise RuntimeError('Missing final output '+name)
(LOG/'build_acceptance.json').write_text(json.dumps({'clone':str(CLONE),'checks':results,'status':'PASS'},indent=2))
print('PASS: fresh clone, standalone tests, parallel reports, incremental and recovery checks',flush=True)
