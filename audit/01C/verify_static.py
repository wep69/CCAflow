import sys,tarfile,json,csv,re,hashlib
from pathlib import Path
p=Path(sys.argv[1]);prev=sys.argv[2]
with tarfile.open(prev) as t:
 old={m.name.split('/',1)[1]:t.extractfile(m).read() for m in t.getmembers() if m.isfile()}
now={f.relative_to(p).as_posix():f.read_bytes() for f in p.rglob('*') if f.is_file()}
manifest=dict((n,h) for h,n in (l.split(None,1) for l in now['MANIFEST.sha256'].decode().splitlines()))
num=json.loads(now['audit/01C/numerical_results.json']); gates=list(csv.DictReader(now['audit/01C/gates.csv'].decode().splitlines())); findings=list(csv.DictReader(now['audit/01C/findings.csv'].decode().splitlines()))
checks={'previous_files_preserved':set(old)<=set(now),'only_authorized_changes':all(now.get(k)==v for k,v in old.items() if k not in {'DESCRIPTION','NEWS.md','MANIFEST.sha256'}),'R_code_unchanged':all(now[k]==v for k,v in old.items() if k.startswith('R/')),'namespace_unchanged':now['NAMESPACE']==old['NAMESPACE'],'71_exports':len(re.findall(r'^export\(',now['NAMESPACE'].decode(),re.M))==71,'32_S3':len(re.findall(r'^S3method\(',now['NAMESPACE'].decode(),re.M))==32,'bibliography_unchanged':now['inst/REFERENCES.bib']==old['inst/REFERENCES.bib'],'tests_unchanged':all(now[k]==v for k,v in old.items() if k.startswith('tests/')),'version':b'Version: 0.2.0.9003' in now['DESCRIPTION'],'findings_19':len(findings)==19 and len({r['id'] for r in findings})==19,'gates_14':len(gates)==14 and len({r['gate'] for r in gates})==14,'R_pending':next(g for g in gates if g['gate']=='G13')['status']=='BLOCKED_RUNTIME','24_reference_checks':num['passed']==num['total']==24 and all(r['passed'] for r in num['checks']),'manifest_complete':set(manifest)==set(now)-{'MANIFEST.sha256'},'manifest_hashes':all(hashlib.sha256(now[n]).hexdigest()==h for n,h in manifest.items())}
print(json.dumps(dict(checks=checks,passed=sum(checks.values()),total=len(checks),manifest_records=len(manifest)),indent=2));sys.exit(0 if all(checks.values()) else 1)
