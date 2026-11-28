"""Audit saved editorial outputs and protected numerical artifacts."""
from pathlib import Path
import base64,hashlib,json,re
import pdfplumber
ROOT=Path(__file__).resolve().parents[2]
P=ROOT/'planning/focused_report_2026-11-28'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
baseline=json.loads((P/'baseline_hashes.json').read_text())
changed=[x for x,v in baseline.items() if sha(ROOT/x)!=v]
assert not changed,changed
result={'protected_artifacts':len(baseline),'changed_protected_artifacts':changed,'documents':{}}
for doc,figs in [('report',['sample_flow','fig01_frequency_experience','fig02_paired_daily','fig03_threat_multinomial','fig04_model_comparison']),('supplement',['supp01_original_threat','supp02_experience'])]:
 pdf=ROOT/(doc+'.pdf');html=(ROOT/(doc+'.html')).read_text()
 normalized_html=re.sub(r'\s+',' ',html)
 if doc=='report':assert 'Does frequent AI use necessarily imply trust in AI and reassurance about work?' in normalized_html
 else:assert 'The original and extension selection tables' in normalized_html and 'displayed in two independent columns' in normalized_html
 images=re.findall(r'data:image/png;base64,([A-Za-z0-9+/=]+)',html)
 hashes=[hashlib.sha256(base64.b64decode(x)).hexdigest() for x in images]
 for f in figs:assert sha(ROOT/'figures'/(f+'.png')) in hashes,(doc,f)
 with pdfplumber.open(pdf) as f:
  pages=[];alltext='';figurefonts=[]
  for n,p in enumerate(f.pages,1):
   text=p.extract_text() or '';alltext+=text+'\n'
   assert p.width<p.height and p.rotation==0,(doc,n,p.width,p.height,p.rotation)
   assert len(text)>500,(doc,n,'near-empty page')
   assert all(c['x0']>=-1 and c['x1']<=p.width+1 for c in p.chars if c['text'].strip()),(doc,n,'off-page text')
   for c in p.chars:
    if 'Helvetica' in c['fontname']:
     m=c['matrix'];actual=c['width'] if abs(m[1])>abs(m[0]) else c['height']
     if c['text'].strip():figurefonts.append(actual)
   pages.append({'page':n,'width':p.width,'height':p.height,'text_characters':len(text),'last_body_text_bottom':max(c['bottom'] for c in p.chars if c['text'].strip() and c['bottom']<p.height-35)})
  if doc=='report':
   assert 6<=len(f.pages)<=7,len(f.pages)
   for x in ['26.5%','25.0%','7.8','13.8','6.21%','1.19%']:assert x in alltext,x
   assert len(re.findall(r'Figure\s*[1-4]\s*:',alltext))==4
   discussion=[p for p in f.pages if (p.extract_text() or '').startswith('Discussion')]
   assert len(discussion)==1,'Discussion must begin its own page'
  assert figurefonts and min(figurefonts)>=8-1e-3,min(figurefonts)
  result['documents'][doc]={'pages':pages,'min_actual_figure_text_pt':min(figurefonts),'embedded_pngs':len(images),'pdf_sha256':sha(pdf),'html_sha256':sha(ROOT/(doc+'.html'))}
 (ROOT/'logs'/('focused_'+doc+'_extracted.txt')).write_text(alltext)
(P/'deliverable_audit.json').write_text(json.dumps(result,indent=2))
print(json.dumps({k:{'pages':len(v['pages']),'min_figure_pt':v['min_actual_figure_text_pt'],'html_pngs':v['embedded_pngs']} for k,v in result['documents'].items()},indent=2))
print('PASS: all protected artifacts unchanged; expected vector text, portrait pages and HTML figures verified')
