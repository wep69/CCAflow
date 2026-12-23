from pathlib import Path
import sys,re,csv,json,collections,hashlib
sys.path.insert(0,str(Path(__file__).parent));from audit_examples import r,exports,mask,close
labels={a[0].strip():a[1:] for a in [x.split('|') for x in Path(__file__).with_name('labels.txt').read_text().splitlines()]}
base=r/'inst/examples/12B6C';base.mkdir(parents=True,exist_ok=True);(base/'topics').mkdir(exist_ok=True)
allcalls=collections.defaultdict(list); topics={}
for p in sorted((r/'man').glob('*.Rd')):
 s=p.read_text();m=re.search(r'\\examples\{',s)
 if not m:continue
 a=m.end();end=close('{'+mask(s[a:]),0)-1;ex=s[a:a+end];masked=mask(ex);topics[p.stem]=(ex,masked)
 guards=[]
 for g in re.finditer(r'\\(dontrun|donttest|dontshow)\s*\{',masked): guards.append((g.start(),close(masked,g.end()-1),g[1]))
 for g in re.finditer(r'\bif\s*\(',masked):
  e=close(masked,g.end()-1); cond=ex[g.start():e+1];j=e+1
  while j<len(masked) and masked[j].isspace():j+=1
  if j<len(masked) and masked[j]=='{':endg=close(masked,j)
  else:
   endg=masked.find('\n',j);endg=endg if endg>=0 else len(masked)
  guards.append((j,endg,cond))
 for v in re.finditer(r'\b('+'|'.join(exports)+r')\s*\(',masked):
  n=v[1];e=close(masked,v.end()-1)+1
  if not re.search(r'\\alias\{'+n+r'\}',s):continue
  line=s[:a+v.start()].count('\n')+1
  ctxt_start=ex.rfind('\n',0,v.start())+1;ctxt_end=ex.find('\n',e);ctxt_end=ctxt_end if ctxt_end>=0 else len(ex)
  context=ex[ctxt_start:ctxt_end].strip();after=ex[ctxt_end:].splitlines()[1:5]
  # Source locator includes exact call, context and next lines (shared setup in topic).
  allcalls[n].append(dict(function=n,topic=p.stem,line=line,start=v.start(),end=e,call=ex[v.start():e],context=context,following='\n'.join(after),guard=' | '.join(g[2] for g in guards if g[0]<=v.start()<=g[1]) or 'none'))
overrides={'cca_simulate':[1,2,3],'cca_agri_data':[1,2,3],'cca_object_schema':[0,2,3]}
selected=[];bytopic=collections.defaultdict(list)
for n in exports:
 a=allcalls[n];idx=overrides.get(n,[0,1,2]);assert len(a)>max(idx),(n,len(a))
 for i,k in enumerate(idx,1):
  d=dict(a[k]);d['case_id']=f'{n}-{i:02d}';d['purpose']=labels[n][i-1]
  d['expected']='RETURN';d['expected_error_pattern']=''
  if n=='cca_bootstrap_grouped' and i==3:d['expected']='EXPECTED_ERROR';d['expected_error_pattern']='At least two clusters'
  if n=='cca_tour_frames' and i==2:d['expected']='EXPECTED_ERROR';d['expected_error_pattern']='exceeds max_points'
  if n=='cca_bootstrap' and i==2:d['expected']='RETURN_SUPPRESSION_ASSERTION_IN_TOPIC'
  if n=='cca_ellipsoid' and i==3:d['expected']='RETURN_SINGULAR_REGION'
  if 'dontrun' in d['guard']:d['profile']='OPT_IN_DONTRUN'
  elif d['guard']!='none':d['profile']='CONDITIONAL_GUARD'
  else:d['profile']='NORMAL_TOPIC'
  d['contrast_basis']='CONTEXT_AND_DOWNSTREAM_USE' if len({re.sub(r'\s+','',a[j]['call']) for j in idx})<3 else 'DIFFERENT_CALL_AND_CONTEXT'
  d['review_state']='CURATED_SOURCE_RUNTIME_PENDING';d['execution']='NOT_RUN';d['script']=f'topics/{d["topic"]}.R';selected.append(d);bytopic[d['topic']].append(d)
fields=['case_id','function','purpose','topic','line','call','context','following','guard','profile','contrast_basis','expected','expected_error_pattern','review_state','execution','script']
with (base/'case_catalog.csv').open('w',newline='',encoding='utf-8') as f:
 w=csv.DictWriter(f,fieldnames=fields,extrasaction='ignore');w.writeheader();w.writerows(selected)
# Add calls instrumentation, using original offsets before converting Rd markup.
for topic,(ex,masked) in topics.items():
 if not bytopic[topic]:continue
 inserts=collections.defaultdict(list)
 for d in bytopic[topic]:
  inserts[d['start']].append(f'.cca_example_call("{d["case_id"]}", ');inserts[d['end']].append(')')
 for pos in sorted(inserts,reverse=True):ex=ex[:pos]+''.join(sorted(inserts[pos],key=lambda t:t!=' )' and t!=')'))+ex[pos:]
 ex=ex.replace(r'\dontrun{','if (.cca_example_include_dontrun) {').replace(r'\donttest{','if (.cca_example_include_dontrun) {').replace(r'\dontshow{','{').replace(r'\%','%').replace(r'\{','{').replace(r'\}','}')
 # Retain all other Rd constructs as explicit failures, not silently remove them.
 assert not re.search(r'\\(?:dontrun|donttest|dontshow|code|link)\{',ex),topic
 hdr='# Generated from man/'+topic+'.Rd. Run through run_examples.R, not directly.\n# Shared topic setup; selected calls are instrumented without changing arguments.\n'
 (base/'topics'/f'{topic}.R').write_text(hdr+ex.strip()+'\n',encoding='utf-8')
# Topic source digest lets user confirm the script corresponds to the exact manual.
with (base/'topic_inventory.csv').open('w',newline='') as f:
 w=csv.writer(f);w.writerow(['topic','manual_sha256','script_sha256','selected_cases'])
 for t,rows in sorted(bytopic.items()):
  if not rows:continue
  w.writerow([t,hashlib.sha256((r/'man'/f'{t}.Rd').read_bytes()).hexdigest(),hashlib.sha256((base/'topics'/f'{t}.R').read_bytes()).hexdigest(),len(rows)])
# A readable index for independent review and navigation.
text=['# CCAflow 12B.6C: curated example catalogue','', 'Three selected use cases for every exported function. The source locator points to the exact Rd topic and line. Cases share topic setup; a different case is not necessarily an independent statistical replicate. No R evaluation was performed. See the CSV for exact calls, guard conditions, source context and expected behavior.','']
for n in exports:
 text+=['## `'+n+'`','']
 for d in selected:
  if d['function']!=n:continue
  text+=[f'- **{d["case_id"]}**: {d["purpose"]}. `{d["topic"]}.Rd:{d["line"]}`. Profile: `{d["profile"]}`. Expected: `{d["expected"]}`.']
 text+=['']
(base/'EXAMPLE_INDEX.md').write_text('\n'.join(text),encoding='utf-8')
print('selected',len(selected),'functions',len({d['function'] for d in selected}),'topics',sum(bool(v) for v in bytopic.values()),'profiles',collections.Counter(d['profile'] for d in selected),'contrast',collections.Counter(d['contrast_basis'] for d in selected))
