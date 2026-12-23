import sys,tarfile,re,csv,json,hashlib
from pathlib import Path
p=Path(sys.argv[1]); prev=Path(sys.argv[2]); a=p/'audit/01B'
def digest(b): return hashlib.sha256(b).hexdigest()
with tarfile.open(prev) as t:
    old={m.name.split('/',1)[1]:t.extractfile(m).read() for m in t.getmembers() if m.isfile()}
now={f.relative_to(p).as_posix():f.read_bytes() for f in p.rglob('*') if f.is_file()}
allowed={'DESCRIPTION','NEWS.md','STATE_OF_ART.md','inst/REFERENCES.bib','MANIFEST.sha256'}
bib=now['inst/REFERENCES.bib'].decode(); keys=re.findall(r'@\w+\{([^,]+),',bib); oldkeys=re.findall(r'@\w+\{([^,]+),',old['inst/REFERENCES.bib'].decode())
def read(n):
    with (a/n).open(encoding='utf-8') as f: return list(csv.DictReader(f))
refs=read('new_references.csv'); req=read('literature_requirements.csv'); gates=read('gates.csv'); eco=read('ecosystem.csv'); dois=[r['doi'].lower() for r in refs if r['doi']]
checks={'all_previous_files_present':set(old)<=set(now),'only_authorized_changes':all(now.get(k)==v for k,v in old.items() if k not in allowed),'all_original_bib_bytes_preserved':now['inst/REFERENCES.bib'].startswith(old['inst/REFERENCES.bib']),'bibliography_count_28':len(keys)==28,'original_14_keys':len(oldkeys)==14 and set(oldkeys)<=set(keys),'unique_keys':len(set(keys))==len(keys),'new_14_keys':len(refs)==14 and {r['key'] for r in refs}==set(keys)-set(oldkeys),'doi_format_unique':len(dois)==12 and len(set(dois))==12 and all(re.fullmatch(r'10\.\d{4,9}/\S+',d) for d in dois),'urls_present':all(r['source_url'].startswith('https://') for r in refs),'original_reference_audit':len(read('original_reference_audit.csv'))==14,'requirements_18':len(req)==18 and len({r['id'] for r in req})==18,'all_requirement_keys_resolved':all(k in keys for r in req for k in r['bib_keys'].split(';')),'ecosystem_11':len(eco)==11,'gates_14':len(gates)==14 and len({g['gate'] for g in gates})==14,'gate_runtime_blocked':next(g for g in gates if g['gate']=='G13')['status']=='BLOCKED_RUNTIME','version':b'Version: 0.2.0.9002' in now['DESCRIPTION'],'manifest':all(digest(now[n])==h for h,n in (line.split(None,1) for line in now['MANIFEST.sha256'].decode().splitlines())) and {line.split(None,1)[1] for line in now['MANIFEST.sha256'].decode().splitlines()}==set(now)-{'MANIFEST.sha256'}}
print(json.dumps({'checks':checks,'passed':sum(checks.values()),'total':len(checks)},indent=2)); sys.exit(0 if all(checks.values()) else 1)
