from pathlib import Path
import csv,re,json,sys
r=Path(sys.argv[1]); desc=(r/'DESCRIPTION').read_text(); direct={}
for field in ['Depends','Imports','Suggests']:
 s=re.search(r'^'+field+r':([^\n]*(?:\n[ \t][^\n]*)*)',desc,re.M).group(1)
 for item in s.split(','):
  m=re.fullmatch(r'\s*([\w.]+)\s*(?:\(([^)]+)\))?\s*',item); name,req=m.groups(); direct[name]=(field,req or '')
with (r/'inst/extdata/environment/r_dependencies.csv').open() as f: rows=list(csv.DictReader(f))
actual={x['package']:(x['declaration'],x['requirement']) for x in rows}
source='\n'.join(p.read_text() for p in (r/'R').glob('*.R'))
refs=set(re.findall(r'\b([A-Za-z][A-Za-z0-9.]*)::(?=[A-Za-z])',source)+re.findall(r'(?:\.cca_require|requireNamespace)\("([^"\n]+)"',source))
checks={'inventory_exact':actual==direct,'unique_declarations':len(actual)==len(rows),'all_literal_references_declared':not (refs-set(direct)),'runtime_not_run':all(x['runtime']=='NOT_RUN' for x in rows),'R_minimum_preserved':actual['R']==('Depends','>= 4.2.0'),'testthat_minimum_preserved':actual['testthat']==('Suggests','>= 3.0.0'),'python_candidate_explicit':'cca-zoo==2.5.0' in (r/'inst/environment/requirements-zoo-candidate.txt').read_text(),'profile_complete':all(x['profile'] for x in rows)}
result={'scope':'static lexical inventory and declared metadata; not dependency resolution or R execution','counts':{k:sum(x['declaration']==k for x in rows) for k in ['Depends','Imports','Suggests']},'direct':len(rows),'literal_referenced_packages':sorted(refs),'undeclared_literal_references':sorted(refs-set(direct)),'checks':checks,'passed':all(checks.values())}
print(json.dumps(result,indent=2));assert result['passed']
