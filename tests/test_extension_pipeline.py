"""Exercise the real Make dependency graph and fresh-checkout allocation."""
from pathlib import Path
import os,re,subprocess,tempfile,sys
ROOT=Path(__file__).resolve().parents[1]

def check_make_recovery():
    source=(ROOT/'Makefile').read_text()
    with tempfile.TemporaryDirectory() as folder:
        d=Path(folder);(d/'Makefile').write_text(source)
        # Dummy all named inputs and outputs, with equal mtimes; dry-run cannot execute R.
        for name in set(re.findall(r'[\w./-]+\.(?:Rmd|R|py|sh|csv|rds|png|json|txt|md|zip|pdf|html)',source)):
            p=d/name;p.parent.mkdir(parents=True,exist_ok=True);p.touch();os.utime(p,(1000000000,1000000000))
        subprocess.run(['make','-q','extensions'],cwd=d,check=True)
        (d/'tables/extension_selection.csv').unlink()
        output=subprocess.check_output(['make','--no-print-directory','-n','extensions'],cwd=d,text=True)
        assert 'scripts/prepare_extension.R' in output,output
        assert 'scripts/fit_extension_models.R' not in output,output
        assert 'scripts/cross_validate_extension.R' not in output,output
    print('PASS: descriptive sibling recovery does not refit models or CV')

def check_fresh_clone_allocation():
    sys.path.insert(0,str(ROOT/'scripts'))
    from acceptance_utils import new_acceptance_clone
    with tempfile.TemporaryDirectory() as folder:
        root=Path(folder);a=new_acceptance_clone(root,'a'*40)
        (a/'modified_source.R').write_text('preserve this')
        b=new_acceptance_clone(root,'a'*40)
        assert a!=b and list(b.iterdir())==[]
        assert (a/'modified_source.R').read_text()=='preserve this'
    print('PASS: repeated acceptance allocates separate empty checkouts')

def check_report_supplement():
    assert "knitr::include_graphics('figures/fig04_trust_threat.png')" in (ROOT/'report.Rmd').read_text()
    print('PASS: supplementary binary threat graphic is included')

if __name__=='__main__':
    if len(sys.argv)>1 and sys.argv[1]=='fresh':check_fresh_clone_allocation()
    elif len(sys.argv)>1 and sys.argv[1]=='make':check_make_recovery()
    else:check_make_recovery();check_fresh_clone_allocation();check_report_supplement()
