"""Reproduce 01D static registry and snapshot checks: python verify_static.py ROOT PARENT_TAR_GZ."""
import csv,sys,tarfile,re,json,hashlib
from pathlib import Path
p=Path(sys.argv[1]); prev=Path(sys.argv[2]); d=p/'audit/01D'
with tarfile.open(prev) as t: old={m.name.split('/',1)[1]:t.extractfile(m).read() for m in t.getmembers() if m.isfile()}
now={f.relative_to(p).as_posix():f.read_bytes() for f in p.rglob('*') if f.is_file()}
def read(f):
 with (d/f).open(encoding='utf-8') as stream: return list(csv.DictReader(stream))
methods=read('method_inventory.csv'); rows=read('capabilities_long.csv'); wide=read('capabilities_matrix.csv'); gates=read('gates.csv'); scenarios=read('acceptance_scenarios.csv'); c=json.loads((d/'capability_contract.json').read_text());
lookup={(r['method'],r['procedure']):r for r in rows}; mids={r['method'] for r in methods}; ops=set(wide[0])-{'method'}; ns=now['NAMESPACE'].decode(); exports=set(re.findall(r'^export\(([^)]+)\)',ns,re.M)); src=now['R/core.R'].decode(); dispatch=re.search(r'cca_fit <- function\(X, Y,\s*method = c\((.*?)\),\s*\.\.\.\)',src,re.S); dispatched=set(re.findall(r'"([a-z_]+)"',dispatch.group(1)))
manifest=dict((n,h) for h,n in (l.split(None,1) for l in now['MANIFEST.sha256'].decode().splitlines()))
checks={
 'previous_files_present':set(old)<=set(now),
 'only_authorized_previous_changes':all(now.get(k)==v for k,v in old.items() if k not in {'DESCRIPTION','NEWS.md','MANIFEST.sha256'}),
 'R_unchanged':all(now[k]==v for k,v in old.items() if k.startswith('R/')),
 'namespace_unchanged':now['NAMESPACE']==old['NAMESPACE'],
 '71_exports':len(exports)==71,
 '32_S3':len(re.findall(r'^S3method\(',ns,re.M))==32,
 'version':b'Version: 0.2.0.9004' in now['DESCRIPTION'],
 'method_count':len(methods)==len(mids)==28,
 'method_entrypoints_exported':all(m['entrypoint'] in exports for m in methods),
 'dispatcher_exact':dispatched=={m['method'] for m in methods if m['dispatcher']=='YES'},
 'zoo_not_public_dispatch': 'zoo' not in dispatched and 'cca_zoo' in exports,
 'source_paths_exist':all(m['source'] in now for m in methods),
 'procedure_count':len(ops)==24,
 'complete_unique_grid':len(rows)==len(lookup)==672 and set(lookup)=={(m,o) for m in mids for o in ops},
 'wide_long_agree':len(wide)==28 and all(w[o]==lookup[w['method'],o]['scientific_policy'] for w in wide for o in ops),
 'state_vocabulary':all(r['current_code'] in c['current_code'] and r['scientific_policy'] in c['scientific_policy'] and r['runtime']=='NOT_RUN' for r in rows),
 'complete_reasons':all(r['reason'] and r['target_phase'] and r['audit_refs'] for r in rows),
 'wilks_classic_only':all(lookup[m,'wilks_bartlett']['scientific_policy']==('CONDITIONAL' if m=='classic' else 'NOT_APPLICABLE') for m in mids),
 'kernel_no_raw_weights':all(lookup[m,'input_linear_weights']['scientific_policy']=='NOT_APPLICABLE' for m in ['kernel','robust_kernel','deep']),
 'legacy_bootstrap_blocked':all(lookup[m,'iid_bootstrap']['scientific_policy']=='BLOCKED' for m in mids),
 'structured_not_dispatched':all(lookup[m,'iid_nested_cv']['current_code']=='REJECTED' for m in ['functional','dynamic','repeated','multiway']),
 '3d_planned':all(lookup[m,'scores_3d']['scientific_policy']=='PLANNED' for m in mids),
 'scenarios_20':len(scenarios)==20 and len({s['id'] for s in scenarios})==20 and all((s['method'],s['procedure']) in lookup and s['status']=='PENDING_IMPLEMENTATION_AND_R' for s in scenarios),
 'contract_not_implemented':not c['implemented'] and 'cca_capabilities' not in exports,
 'gates_14':len(gates)==14 and len({g['gate'] for g in gates})==14,
 'runtime_gate_pending':next(g for g in gates if g['gate']=='G13')['status']=='BLOCKED_RUNTIME',
 'parent_hash':(d/'parent.sha256').read_text().split()[0]==hashlib.sha256(prev.read_bytes()).hexdigest(),
 'manifest_complete':set(manifest)==set(now)-{'MANIFEST.sha256'},
 'manifest_hashes':all(hashlib.sha256(now[n]).hexdigest()==h for n,h in manifest.items())}
print(json.dumps(dict(checks=checks,passed=sum(checks.values()),total=len(checks),manifest_records=len(manifest)),indent=2));sys.exit(0 if all(checks.values()) else 1)
