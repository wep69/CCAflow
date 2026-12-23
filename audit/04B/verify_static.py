import sys,pathlib,tarfile,hashlib,re,csv,json
p=pathlib.Path(sys.argv[1]);parent=pathlib.Path(sys.argv[2]);ph=sys.argv[3];d=p/'audit'/ph
sha=lambda b:hashlib.sha256(b).hexdigest()
with tarfile.open(parent) as t:old={m.name.split('/',1)[1]:t.extractfile(m).read() for m in t.getmembers() if m.isfile()}
now={f.relative_to(p).as_posix():f.read_bytes() for f in p.rglob('*') if f.is_file()}
allowed=set(json.loads((d/'allowed_changes.json').read_text())); manifest={n:h for h,n in (l.split(None,1) for l in now['MANIFEST.sha256'].decode().splitlines())}; ns=lambda b,k:set(re.findall(r'^'+k+r'\(([^)]+)\)',b.decode(),re.M));ex=ns(now['NAMESPACE'],'export');s3=ns(now['NAMESPACE'],'S3method');code='\n'.join(v.decode() for k,v in now.items() if k.startswith('R/'));rd='\n'.join(v.decode() for k,v in now.items() if k.startswith('man/')); rows=lambda f:list(csv.DictReader(f.open()))
def balanced(s):
 stack=[];quote=None;comment=False;esc=False
 for c in s:
  if comment:
   if c=='\n':comment=False
   continue
  if quote:
   if esc:esc=False
   elif c=='\\':esc=True
   elif c==quote:quote=None
   continue
  if c=='#':comment=True;continue
  if c in ["'",'"','`']:quote=c;continue
  if c in '([{':stack.append(c)
  elif c in ')]}':
   if not stack or stack.pop()!='([{'[')]}'.index(c)]:return False
 return not stack and quote is None
checks={'parent_hash':(d/'parent.sha256').read_text().split()[0]==sha(parent.read_bytes()),'all_parent_files':set(old)<=set(now),'only_allowed_changes':all(now.get(k)==v for k,v in old.items() if k not in allowed),'exports_preserved':ns(old['NAMESPACE'],'export')<=ex,'s3_preserved':ns(old['NAMESPACE'],'S3method')<=s3,'export_definitions':all(re.search(r'^'+re.escape(n)+r'\s*<-\s*function\s*\(',code,re.M) for n in ex),'export_aliases':all('\\alias{'+n+'}' in rd for n in ex),'manifest_complete':set(manifest)==set(now)-{'MANIFEST.sha256'},'manifest_hashes':all(sha(now[n])==h for n,h in manifest.items()),'gates_14':len({r['gate'] for r in rows(d/'gates.csv')})==14,'runtime_pending':next(r for r in rows(d/'gates.csv') if r['gate']=='G13')['status']=='BLOCKED_RUNTIME','roadmap_60':len({r['id'] for r in rows(d/'roadmap.csv')})==60,'roadmap_progress':sum(r['state']=='DELIVERED_STATIC_RUNTIME_PENDING' for r in rows(d/'roadmap.csv'))=={'04B':16,'04C':17,'04D':17}[ph] and sum(r['state']=='PARTIAL_SOURCE_RUNTIME_PENDING' for r in rows(d/'roadmap.csv'))=={'04B':1,'04C':1,'04D':2}[ph],'new_R_lexical_balance':all(balanced(v.decode()) for k,v in now.items() if (k.startswith('R/') or k.startswith('tests/')) and k.endswith('.R') and old.get(k)!=v)}
print(json.dumps(dict(phase=ph,checks=checks,passed=sum(checks.values()),total=len(checks),exports=len(ex),s3=len(s3),manifest_records=len(manifest)),indent=2));assert all(checks.values())
