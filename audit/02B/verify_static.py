import sys,tarfile,hashlib,re,json,csv
from pathlib import Path
p=Path(sys.argv[1]); phase=sys.argv[2]; parent=Path(sys.argv[3]); d=p/'audit'/phase
with tarfile.open(parent) as t: old={m.name.split('/',1)[1]:t.extractfile(m).read() for m in t.getmembers() if m.isfile()}
now={f.relative_to(p).as_posix():f.read_bytes() for f in p.rglob('*') if f.is_file()}
sha=lambda x:hashlib.sha256(x).hexdigest()
read=lambda f:list(csv.DictReader(f.open(encoding='utf-8')))
exp=lambda b:set(re.findall(r'^export\(([^)]+)\)',b.decode(),re.M))
s3=lambda b:set(re.findall(r'^S3method\(([^)]+)\)',b.decode(),re.M))
manifest=dict((n,h) for h,n in (l.split(None,1) for l in now['MANIFEST.sha256'].decode().splitlines()))
allowed={'DESCRIPTION','NEWS.md','MANIFEST.sha256','NAMESPACE'}
new=exp(now['NAMESPACE'])-exp(old['NAMESPACE'])
code='\n'.join(v.decode() for k,v in now.items() if k.startswith('R/'))
rd='\n'.join(v.decode() for k,v in now.items() if k.startswith('man/'))
checks={'parent_hash':(d/'parent.sha256').read_text().split()[0]==sha(parent.read_bytes()),'previous_files_present':set(old)<=set(now),'previous_content_preserved':all(now[k]==v for k,v in old.items() if k not in allowed),'old_exports_preserved':exp(old['NAMESPACE'])<=exp(now['NAMESPACE']),'old_S3_preserved':s3(old['NAMESPACE'])<=s3(now['NAMESPACE']),'new_exports_defined':all(re.search(r'^'+re.escape(n)+r'\s*<-\s*function\s*\(',code,re.M) for n in new),'new_exports_documented':all('\\alias{'+n+'}' in rd for n in new),'manifest_complete':set(manifest)==set(now)-{'MANIFEST.sha256'},'manifest_hashes':all(sha(now[n])==h for n,h in manifest.items()),'gates_14':len(read(d/'gates.csv'))==14 and len({r['gate'] for r in read(d/'gates.csv')})==14,'runtime_not_certified':next(r for r in read(d/'gates.csv') if r['gate']=='G13')['status']=='BLOCKED_RUNTIME','version':('Version: '+{'01E':'0.2.0.9005','02A':'0.3.0.9001','02B':'0.3.0.9002'}[phase]).encode() in now['DESCRIPTION']}
r=read(p/'audit/01E/roadmap.csv'); ids=[a['id'] for a in r]
checks.update({'roadmap_60':len(ids)==len(set(ids))==60,'roadmap_acyclic':all(all(x in ids[:i] for x in a['depends_on'].split(';') if x) for i,a in enumerate(r)),'trace_targets_valid':all(set(a['roadmap_ids'].split(';'))-{' '}<=set(ids) for a in read(p/'audit/01E/traceability.csv') if a['roadmap_ids'])})
if phase=='01E': checks['namespace_unchanged']=now['NAMESPACE']==old['NAMESPACE']
if phase=='02A': checks['new_api_exact']=new=={'cca_object_schema','cca_upgrade_object'}
if phase=='02B': checks['new_api_exact']=new=={'cca_prepare_design','cca_apply_recipe'}
checks['legacy_R_unchanged']=all(now[k]==v for k,v in old.items() if k.startswith('R/'))
print(json.dumps({'phase':phase,'checks':checks,'passed':sum(checks.values()),'total':len(checks),'manifest_records':len(manifest),'exports':len(exp(now['NAMESPACE'])),'s3':len(s3(now['NAMESPACE']))},indent=2));sys.exit(0 if all(checks.values()) else 1)
