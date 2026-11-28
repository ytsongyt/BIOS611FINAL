"""Fresh-clone and Make recovery acceptance, using only the standard library."""
from pathlib import Path
import subprocess,json,time
ROOT=Path(__file__).resolve().parents[1]
LOG=ROOT/'logs'
LOG.mkdir(exist_ok=True)
results=[]
BRANCH=subprocess.check_output(['git','branch','--show-current'],cwd=ROOT,text=True).strip()
HEAD=subprocess.check_output(['git','rev-parse','HEAD'],cwd=ROOT,text=True).strip()
# Preserve older acceptance copies; each source commit gets its own checkout.
CLONE=ROOT/'_repro_check'/('extension-'+HEAD[:12])
CLONE.parent.mkdir(exist_ok=True)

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
    clone_head=subprocess.check_output(['git','rev-parse','HEAD'],cwd=CLONE,text=True).strip()
    if clone_head!=HEAD: raise RuntimeError('Acceptance clone has an unexpected source commit')

docker(['make','clean'],'accept_clean')
docker(['make','test'],'accept_fresh_tests')
docker(['make','-j2','all'],'accept_fresh_all')
docker(['make','-q','all'],'accept_fresh_incremental')

# Missing siblings must be recreated without rewriting byte-identical siblings.
fig2=CLONE/'figures/fig02_paired_daily.png'
fig2before=fig2.stat().st_mtime_ns
for filename,label in [
    ('tables/sensitivity_coefficients.csv','legacy_model'),
    ('tables/threat_multinomial_contrasts.csv','extension_model'),
    ('tables/folds_threat_multinomial.csv','extension_cv')]:
    docker(['rm',filename],'accept_remove_'+label+'_sibling')
    docker(['make','-j2','all'],'accept_missing_'+label+'_sibling')
    docker(['make','-q','all'],'accept_'+label+'_recovery_incremental')
    if fig2.stat().st_mtime_ns!=fig2before:
        raise RuntimeError('Unchanged figure rebuilt during '+label+' sibling recovery')

docker(['rm','logs/session_info.txt'],'accept_remove_runtime_record')
docker(['make','check'],'accept_missing_runtime_record')
docker(['make','-q','check'],'accept_runtime_incremental')
if not (CLONE/'logs/session_info.txt').is_file(): raise RuntimeError('Runtime record not restored')

docker(['rm','figures/fig03_threat_multinomial.png'],'accept_remove_extension_figure')
docker(['make','-j2','all'],'accept_missing_extension_figure')
docker(['make','-q','all'],'accept_figure_recovery_incremental')
if fig2.stat().st_mtime_ns!=fig2before: raise RuntimeError('Unrelated figure rebuilt')

docker(['touch','scripts/fig_extension03.R'],'accept_touch_one_figure')
docker(['make','-j2','all'],'accept_changed_one_figure')
docker(['make','-q','all'],'accept_final_incremental')
if fig2.stat().st_mtime_ns!=fig2before:
    raise RuntimeError('Unrelated figure rebuilt after one figure-script change')

for name in ['report.pdf','report.html','RESULTS_SUMMARY_ZH.md']:
    if not (CLONE/name).is_file(): raise RuntimeError('Missing final output '+name)
(LOG/'build_acceptance.json').write_text(json.dumps({'clone':str(CLONE),'branch':BRANCH,'source_commit':HEAD,'checks':results,'status':'PASS'},indent=2))
print('PASS: fresh clone, standalone tests, parallel reports, incremental and recovery checks',flush=True)
