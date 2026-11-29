"""Check report dependencies and recovery of generated analysis outputs."""
from pathlib import Path
import os,re,subprocess,tempfile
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

def check_report_supplement():
    assert "fig_file('supp01_original_threat')" in (ROOT/'supplement.Rmd').read_text()
    print('PASS: supplementary binary threat graphic is included')

if __name__=='__main__':
    check_make_recovery()
    check_report_supplement()
