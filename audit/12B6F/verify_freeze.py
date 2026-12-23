from pathlib import Path
import sys,csv,json,re,hashlib,collections,tarfile,subprocess,importlib.util,shutil
sys.dont_write_bytecode=True
p=Path(sys.argv[1]).resolve(); parent=Path(sys.argv[2]).resolve(); baseline=Path(sys.argv[3]).resolve(); a=p/'audit/12B6F'; base=p/'inst/examples/12B6C'; read=lambda f:list(csv.DictReader(f.open(encoding='utf-8',newline='')));sha=lambda b:hashlib.sha256(b).hexdigest()
with tarfile.open(parent) as t: old={m.name.removeprefix('CCAflow/'):t.extractfile(m).read() for m in t.getmembers() if m.isfile()}
reg=json.loads(subprocess.check_output([sys.executable,str(p/'audit/12B3/verify_registry.py'),str(p),str(baseline)],text=True))
spec=importlib.util.spec_from_file_location('audit_examples',p/'audit/12B6C/audit_examples.py'); mod=importlib.util.module_from_spec(spec);spec.loader.exec_module(mod); calls=mod.calls();ns=set(mod.exports)
cat=read(base/'case_catalog.csv'); ti=read(base/'topic_inventory.csv'); counts=collections.Counter(x['function'] for x in cat); topics=collections.Counter(x['topic'] for x in cat)
locators=[x['case_id'] for x in cat if any(y['topic']==x['topic']+'.Rd' and y['line']==int(x['line']) and y['call']==x['call'] for y in calls[x['function']])]
instr=collections.Counter(re.findall(r'\.cca_example_call\("([^"]+)"', '\n'.join(f.read_text() for f in (base/'topics').glob('*.R'))))
case_map={x['case_id']:x for x in cat}; cross=read(p/'audit/12B6D/case_crosswalk.csv'); render=read(p/'inst/documentation/portal_render_ledger.csv')
files={str(f.relative_to(p)):f for f in p.rglob('*') if f.is_file()}; changed=sorted(k for k,v in old.items() if k in files and files[k].read_bytes()!=v); permitted={'DESCRIPTION','README.md','LOCAL_VALIDATION.md','NEWS.md','cran-comments.md','inst/environment/README.md','inst/documentation/RELEASE_STATUS.md','inst/documentation/portal/index.html','MANIFEST.sha256'}
find=read(a/'findings.csv');gates=read(a/'gates.csv');road=read(a/'roadmap.csv');scope=read(a/'release_scope.csv');method=read(a/'method_scope.csv'); backlog=read(a/'partial_backlog.csv');tasks=read(a/'validation_tasks.csv'); src=read(p/'inst/extdata/compatibility/capabilities_long.csv'); ver=re.search(r'^Version: (.*)$',(p/'DESCRIPTION').read_text(),re.M)[1]
checks={
 'parent_manifest_valid':all(sha(old[k])==h for h,k in [s.split('  ',1) for s in old['MANIFEST.sha256'].decode().splitlines()]),
 'no_parent_files_removed':set(old)<=set(files),
 'only_authorized_existing_changes':set(changed)<=permitted,
 'R_Rd_tests_and_Rmd_byte_identical':all(files[k].read_bytes()==v for k,v in old.items() if k.startswith(('R/','man/','tests/','vignettes/'))),
 'namespace_identical':files['NAMESPACE'].read_bytes()==old['NAMESPACE'],
 'registry_checks_14':reg['passed']==reg['total']==14,
 'scope_preserves_all_fields':len(scope)==870 and all({k:y[k] for k in x}==x and y['certification']=='NOT_RUN' for x,y in zip(src,scope)),
 '29_methods_no_certification':len(method)==29 and all(x['runtime']=='NOT_RUN' and sum(int(x[k]) for k in ['descriptive','exploratory','external','inference','blocked','not_applicable'])==30 for x in method),
 '498_cases_three_per_export':len(cat)==498 and set(counts)==ns and set(counts.values())=={3} and len(case_map)==498,
 '498_exact_manual_locators':len(locators)==498,
 '498_single_instrumentation':instr==collections.Counter(case_map.keys()),
 '49_topic_hashes_match':len(ti)==49 and all(sha((p/'man'/f"{x['topic']}.Rd").read_bytes())==x['manual_sha256'] and sha((base/'topics'/f"{x['topic']}.R").read_bytes())==x['script_sha256'] and int(x['selected_cases'])==topics[x['topic']] for x in ti),
 '117_vignette_case_crosswalk':len(cross)==117 and all(x['case_id'] in case_map and (p/'vignettes'/x['vignette']).is_file() and x['line']==case_map[x['case_id']]['line'] for x in cross),
 'all_examples_not_run':all(x['execution']=='NOT_RUN' for x in cat),
 '40_rendered_chapters_unchanged':len(render)==40 and all((p/'inst/documentation/portal'/x['file']).stat().st_size==int(x['bytes']) and x['R_execution']=='NOT_RUN' and not x['warnings'] for x in render),
 '46_vignette_sources':len(list((p/'vignettes').glob('*.Rmd')))==46,
 '4_PDFs_unchanged':len(list((p/'inst/documentation').glob('*.pdf')))==4 and all(files[k].read_bytes()==v for k,v in old.items() if k.startswith('inst/documentation/') and k.endswith('.pdf')),
 'bibliographies_identical':files['inst/REFERENCES.bib'].read_bytes()==files['vignettes/CCAflow-references.bib'].read_bytes(),
 '21_findings_retained':len(find)==21 and {x['id'] for x in find}=={x['id'] for x in read(p/'audit/12B6E/findings.csv')} and all(x['acceptance_evidence'] for x in find),
 '19_partial_backlog_retained':len(backlog)==19 and all(x['runtime']=='NOT_RUN' for x in backlog),
 '14_gates_unchanged_status':len(gates)==14 and {x['gate']:x['status'] for x in gates}=={x['gate']:x['status'] for x in read(p/'audit/12B6E/gates.csv')},
 '60_roadmap_no_promotion':len(road)==60 and road==read(p/'audit/12B6E/roadmap.csv'),
 '12_validation_tasks_not_run':len(tasks)==12 and all(x['state']=='NOT_RUN' for x in tasks),
 'current_version_consistent':ver=='0.9.3.9017' and all(ver in files[k].read_text() for k in ['README.md','LOCAL_VALIDATION.md','cran-comments.md','inst/environment/README.md','inst/documentation/RELEASE_STATUS.md','inst/documentation/portal/index.html']),
 'release_blockers_retained':all(next(x for x in find if x['id']==k)['estado'] in {'OPEN','PARTIAL'} for k in ['F01','F06','F15'])}
result={'checks':checks,'passed':sum(checks.values()),'total':len(checks),'registry':reg,'changed_existing_files':changed,'parent_manifest_entries':len(old)-1,'findings_by_state':dict(collections.Counter(x['estado'] for x in find)),'scope_by_class':dict(collections.Counter(x['freeze_class'] for x in scope)),'gates_by_status':dict(collections.Counter(x['status'] for x in gates)),'roadmap_by_state':dict(collections.Counter(x['state'] for x in road)),'R_available':bool(shutil.which('R')),'Rscript_available':bool(shutil.which('Rscript')),'runtime':'NOT_RUN','scope':'source and provenance audit; not statistical or R certification'}
print(json.dumps(result,indent=2));assert all(checks.values()),[k for k,v in checks.items() if not v]
