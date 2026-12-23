import re, csv, json, hashlib, pathlib, collections, sys, shutil
P=pathlib.Path(sys.argv[1]); out=pathlib.Path(sys.argv[2]);out.mkdir(parents=True,exist_ok=True)
def read(p): return p.read_text(encoding='utf-8')
def writecsv(name,rows,fields=None):
    with (out/name).open('w',encoding='utf-8',newline='') as f:
        w=csv.DictWriter(f,fieldnames=fields or list(rows[0]));w.writeheader();w.writerows(rows)
def mask(s,comments=True):
    # Preserve offsets; replace quoted contents and comments, not an R parser.
    return re.sub(r'"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\'|`(?:\\.|[^`\\])*`'+(r'|#[^\n]*' if comments else ''), lambda m: re.sub(r'[^\n]',' ',m.group()),s,flags=re.S)
def endpar(s,i):
    depth=0
    for j in range(i,len(s)):
        if s[j]=='(': depth+=1
        elif s[j]==')':
            depth-=1
            if depth==0:return j
    return None
def split_args(s):
    st=[]; start=0; parts=[]
    for i,c in enumerate(s):
        if c in '([{':st.append(c)
        elif c in ')]}':
            if st:st.pop()
        elif c==',' and not st:parts.append(s[start:i]);start=i+1
    parts.append(s[start:]);return parts
def args(s):return [a.strip().split('=')[0].strip() for a in split_args(s) if a.strip()]
def line(s,i):return s.count('\n',0,i)+1
ns=read(P/'NAMESPACE'); exports=re.findall(r'^export\(([^)]+)\)',ns,re.M); s3=re.findall(r'^S3method\(([^,]+),([^\)]+)\)',ns,re.M)
code={str(p.relative_to(P)):read(p) for p in sorted((P/'R').glob('*.R'))};defs=collections.defaultdict(list);balance=[]
for path,s in code.items():
    m=mask(s); stack=[]; bad=[]
    for i,c in enumerate(m):
        if c in '([{':stack.append((c,i))
        elif c in ')]}':
            if not stack or stack[-1][0] != {')':'(',']':'[','}':'{'}[c]: bad.append(line(s,i))
            else:stack.pop()
    if stack or bad:balance.append({'file':path,'unmatched':len(stack),'mismatch_lines':bad})
    for x in re.finditer(r'^\s*([.A-Za-z][\w.]*)\s*<-\s*function\s*\(',m,re.M):
        e=endpar(m,x.end()-1)
        if e is not None: defs[x[1]].append((path,line(s,x.start(1)),args(m[x.end():e])))
rd={str(p.relative_to(P)):read(p) for p in sorted((P/'man').glob('*.Rd'))}; aliases=collections.defaultdict(list); usages=collections.defaultdict(list)
for path,s in rd.items():
    for a in re.findall(r'\\alias\{([^}]+)\}',s):aliases[a].append(path)
    u=re.search(r'\\usage\{(.*?)\n\}',s,re.S)
    if u:
        m=mask(u[1]);
        for x in re.finditer(r'(?m)^\s*([.A-Za-z][\w.]*)\s*\(',m):
            e=endpar(m,x.end()-1)
            if e is not None: usages[x[1]].append((path,args(m[x.end():e])))
rows=[];mismatch=[]
for n in exports:
    d=defs[n];u=usages[n];form=d[0][2] if len(d)==1 else []
    status='MATCH' if any(a==form for _,a in u) else 'MISSING_USAGE_OR_DIFFERENT_FORMALS'
    if status!='MATCH':mismatch.append(n)
    rows.append(dict(symbol=n,definition=';'.join(f'{p}:{l}' for p,l,_ in d),formal_arguments=';'.join(form),manual=';'.join(aliases[n]),usage_arguments=' | '.join(';'.join(a) for _,a in u),usage_status=status,definition_count=len(d),alias_count=len(aliases[n]),runtime='NOT_RUN'))
writecsv('api_audit.csv',rows)
s3rows=[dict(generic=g,cls=c,definition=';'.join(f'{p}:{l}' for p,l,_ in defs[g+'.'+c]),status='FOUND' if defs[g+'.'+c] else 'NOT_FOUND_BY_SCANNER') for g,c in s3];writecsv('s3_audit.csv',s3rows)
# Named arguments only: conservative exact-name check; skip ... and potential partial matching.
examples={}
for path,s in rd.items():
    z=re.search(r'\\examples\{(.*)\}\s*$',s,re.S)
    if z: examples[path]=(z[1],s.count('\n',0,z.start(1))+1)
for p in sorted((P/'vignettes').glob('*.Rmd')):
    s=read(p); buf=list(s);keep=set()
    for z in re.finditer(r'^```\{r[^\n]*\}\s*\n(.*?)^```\s*$',s,re.M|re.S):keep.update(range(z.start(1),z.end(1)))
    examples[str(p.relative_to(P))]=(''.join(c if i in keep or c=='\n' else ' ' for i,c in enumerate(buf)),1)
for p in sorted((P/'inst/case-studies').glob('*.R')):examples[str(p.relative_to(P))]=(read(p),1)
callrows=[];counts=collections.Counter();suspects=[]
for path,(s,offset) in examples.items():
    m=mask(s)
    for x in re.finditer(r'\b((?:cca_|theme_cca_)[A-Za-z0-9_]+)\s*\(',m):
        n=x[1];e=endpar(m,x.end()-1)
        if e is None:continue
        counts[(path,n)]+=1
        if n not in exports: reason='NOT_EXPORTED'
        elif len(defs[n])!=1:continue
        else:
            f=defs[n][0][2]; named=[z[1] for a in split_args(m[x.end():e]) if (z:=re.match(r'^\s*([A-Za-z.][\w.]*)\s*=(?!=)',a))];unknown=[a for a in named if a not in f and not any(q.startswith(a) for q in f)]
            reason='UNKNOWN_NAMED_ARGUMENT:'+','.join(unknown) if unknown and '...' not in f else ''
        if reason:suspects.append(dict(file=path,line=offset+line(s,x.start())-1,function=n,reason=reason))
writecsv('call_review.csv',suspects,['file','line','function','reason'])
exrows=[dict(function=n,rd_calls=sum(v for (p,k),v in counts.items() if k==n and p.startswith('man/')),vignette_calls=sum(v for (p,k),v in counts.items() if k==n and p.startswith('vignettes/')),case_calls=sum(v for (p,k),v in counts.items() if k==n and p.startswith('inst/')),runtime='NOT_RUN',contrast='NOT_CERTIFIED') for n in exports];writecsv('example_audit.csv',exrows)
manifest={n:h for h,n in (l.split('  ',1) for l in read(P/'MANIFEST.sha256').splitlines() if l)};files={str(p.relative_to(P)):hashlib.sha256(p.read_bytes()).hexdigest() for p in P.rglob('*') if p.is_file() and p.name!='MANIFEST.sha256'}
refs=set(re.findall(r'(?m)^@\w+\{([^,]+),',read(P/'vignettes/CCAflow-references.bib'))); cited=set(); missing=[]
for p in sorted((P/'vignettes').glob('[0-9]*.Rmd')):
    keys=set(re.findall(r'@([A-Za-z][A-Za-z0-9_:-]+)',read(p)));cited|=keys;missing.extend((p.name,k) for k in keys-refs)
# namespace package dependencies, lexical only
used=collections.defaultdict(set)
for path,s in code.items():
    for pkg in re.findall(r'\b([A-Za-z][\w.]*)\s*:::{0,1}',mask(s)):used[pkg].add(path)
desc=read(P/'DESCRIPTION');declared=set(['base'])
for field in ['Depends','Imports','Suggests','LinkingTo']:
    z=re.search(r'^'+field+r':(.*(?:\n[ \t].*)*)',desc,re.M)
    if z:declared|=set(re.findall(r'(?:^|,)\s*([A-Za-z][\w.]*)',z[1]))
writecsv('namespace_dependencies.csv',[dict(package=p,declared=p in declared,source_files=';'.join(sorted(v)),runtime='NOT_RUN') for p,v in sorted(used.items())])
# compare original API and S3 inventory
original=list(csv.DictReader((P/'audit/01A/api_inventory.csv').open())); orig_exports={r['symbol'] for r in original if r['kind']=='export'}
result=dict(runtime='NOT_RUN',scope='lexical audit, not R parse or semantic execution',exports=len(exports),unique_exports=len(set(exports)),original_exports=len(orig_exports),original_exports_missing=sorted(orig_exports-set(exports)),export_definitions_found=sum(len(defs[n])==1 for n in exports),export_aliases_found=sum(bool(aliases[n]) for n in exports),duplicate_export_aliases=[n for n in exports if len(aliases[n])>1],usage_matches=len(exports)-len(mismatch),usage_review=mismatch,s3=len(s3),s3_definitions_found=sum(r['status']=='FOUND' for r in s3rows),r_files=len(code),rd_files=len(rd),lexical_balance_findings=balance,test_files=len(list((P/'tests/testthat').glob('test-*.R'))),test_that_calls=sum(len(re.findall(r'\btest_that\s*\(',mask(read(p)))) for p in (P/'tests/testthat').glob('test-*.R')),manifest_entries=len(manifest),manifest_hash_mismatches=sorted(k for k in manifest.keys()&files.keys() if manifest[k]!=files[k]),manifest_missing=sorted(manifest.keys()-files.keys()),manifest_unlisted=sorted(files.keys()-manifest.keys()),rd_call_occurrences=sum(r['rd_calls'] for r in exrows),rd_three_calls=sum(r['rd_calls']>=3 for r in exrows),named_call_review=len(suspects),new_vignettes=len(list((P/'vignettes').glob('[0-9]*.Rmd'))),bib_keys=len(refs),cited_keys=len(cited),unresolved_citations=missing,uncited_bib_keys=sorted(refs-cited),namespace_packages=sorted(used),undeclared_namespace_packages=sorted(set(used)-declared),R_available=bool(shutil.which('R')),Rscript_available=bool(shutil.which('Rscript')))
(out/'static_results.json').write_text(json.dumps(result,indent=2,ensure_ascii=False)+'\n');print(json.dumps(result,indent=2))
