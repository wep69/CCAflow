from pathlib import Path
import hashlib,json,re,sys,tarfile,shutil
root=Path(sys.argv[1]); parent=Path(sys.argv[2]); sha=lambda b:hashlib.sha256(b).hexdigest()
with tarfile.open(parent) as t: old={m.name.split('/',1)[1]:t.extractfile(m).read() for m in t.getmembers() if m.isfile()}
files={str(f.relative_to(root)):f for f in root.rglob('*') if f.is_file()}
ns=files['NAMESPACE'].read_text(); exports=re.findall(r'^export\(([^)]+)\)',ns,re.M);s3=re.findall(r'^S3method\(([^,]+),\s*([^)]+)\)',ns,re.M)
rfiles=[f for k,f in files.items() if k.startswith('R/') and k.endswith('.R')]; rd=[f for k,f in files.items() if k.startswith('man/') and k.endswith('.Rd')]
rs='\n'.join(f.read_text() for f in rfiles); ors='\n'.join(v.decode() for k,v in old.items() if k.startswith('R/') and k.endswith('.R')); rds='\n'.join(f.read_text() for f in rd)
# Lexically ignore comments and quoted strings; not an R parser.
def scan(s):
 stack=[];quote=None;esc=False;comment=False
 for i,c in enumerate(s):
  if comment:
   if c=='\n':comment=False
   continue
  if quote:
   if esc:esc=False
   elif c=='\\':esc=True
   elif c==quote:quote=None
   continue
  if c=='#':comment=True;continue
  if c in "\"'`":quote=c;continue
  if c in '([{':stack.append(c)
  elif c in ')]}':
   if not stack or '([{'.index(stack.pop())!=')]}'.index(c):return False
 return not stack and not quote
def signature(s,n):
 m=re.search(r'^\s*'+re.escape(n)+r'\s*<-\s*function\s*\(',s,re.M)
 if not m:return None
 pos=m.end();level=1;quote=None;esc=False
 for i in range(pos,len(s)):
  c=s[i]
  if quote:
   if esc:esc=False
   elif c=='\\':esc=True
   elif c==quote:quote=None
   continue
  if c in "\"'`":quote=c;continue
  if c=='(':level+=1
  elif c==')':
   level-=1
   if level==0:return re.sub(r'\s+','',s[pos:i])
 return None
sig=[n for n in exports if signature(rs,n)==signature(ors,n) and signature(rs,n)!=None]
# S3 signatures may be declared with quoted method names; verify registration and named definitions.
s3found=[f'{g.strip()}.{cl.strip()}' for g,cl in s3 if re.search(r'^\s*'+re.escape(g.strip()+'.'+cl.strip())+r'\s*<-\s*function\s*\(',rs,re.M)]
manifest={line.split('  ',1)[1]:line.split('  ',1)[0] for line in files['MANIFEST.sha256'].read_text().splitlines() if line}
bad=[k for k,v in manifest.items() if k not in files or sha(files[k].read_bytes())!=v]
alias=[n for n in exports if len(re.findall(r'\\alias\{'+re.escape(n)+r'\}',rds))>=1]
lex=[str(f.relative_to(root)) for f in rfiles if not scan(f.read_text())]
tests=[f for k,f in files.items() if k.startswith('tests/testthat/') and k.endswith('.R')]
res={'scope':'lexical and archive checks only, not R parsing or execution','runtime':'NOT_RUN','R_available':bool(shutil.which('R')),'Rscript_available':bool(shutil.which('Rscript')),'exports':len(exports),'public_signatures_unchanged':len(sig),'export_aliases_found':len(alias),'s3':len(s3),'s3_definitions_found':len(s3found),'r_files':len(rfiles),'rd_files':len(rd),'test_files':len(tests),'test_that_calls':sum(len(re.findall(r'\btest_that\s*\(',f.read_text())) for f in tests),'lexical_balance_findings':lex,'manifest_entries':len(manifest),'manifest_mismatches':bad,'manifest_unlisted':sorted(set(files)-set(manifest)-{'MANIFEST.sha256'}),'manifest_missing':sorted(set(manifest)-set(files)),'prior_files_preserved':set(old)<=set(files),'NAMESPACE_identical':files['NAMESPACE'].read_bytes()==old['NAMESPACE'],'rd_three_calls':sum(len(re.findall(r'\b'+re.escape(n)+r'\s*\(', '\n'.join(re.findall(r'\\examples\{([\s\S]*)',rds))))>=3 for n in exports)}
res['checks_passed']=all([len(exports)==166,len(set(exports))==166,len(sig)==166,len(alias)==166,len(s3)==34,len(s3found)==34,not lex,not bad,not res['manifest_missing'],not res['manifest_unlisted'],res['prior_files_preserved'],res['NAMESPACE_identical']])
print(json.dumps(res,indent=2));assert res['checks_passed']
