#!/usr/bin/env python3
"""Source-level regression checks; standard library only. Not an R parser."""
from pathlib import Path
import re, hashlib, collections, json, sys, csv
p=Path(sys.argv[1]).resolve() if len(sys.argv)>1 else Path(__file__).resolve().parents[2]
a=p/'audit/01A'
def digest(f): return hashlib.sha256(f.read_bytes()).hexdigest()
checks=[]
def record(name, passed, detail=''):
    checks.append(dict(check=name,status='PASS' if passed else 'FAIL',detail=str(detail)))
def manifest(f): return {x.split(None,1)[1].strip().removeprefix('./'):x.split()[0] for x in f.read_text().splitlines() if x.strip()}
def balanced(s):
    stack=[]; quote=None; escape=False; comment=False
    for c in s:
        if comment:
            if c=='\n': comment=False
            continue
        if quote:
            if escape: escape=False
            elif c=='\\': escape=True
            elif c==quote: quote=None
            continue
        if c in ('"',"'",'`'): quote=c; continue
        if c=='#': comment=True; continue
        if c in '([{': stack.append(c)
        elif c in ')]}':
            if not stack or stack.pop()!='([{'[')]}'.index(c)]: return False
    return not stack and quote is None
base=manifest(a/'baseline_files.sha256'); allowed={'DESCRIPTION','NEWS.md','.Rbuildignore','MANIFEST.sha256'}
changed=[k for k,v in base.items() if not (p/k).is_file() or digest(p/k)!=v]
record('baseline preservation',set(changed)<=allowed,changed)
record('all original files retained',all((p/k).is_file() for k in base),len(base))
record('only audit directory added',all(x.relative_to(p).as_posix() in base or x.relative_to(p).as_posix().startswith('audit/01A/') for x in p.rglob('*') if x.is_file()))
ns=(p/'NAMESPACE').read_text(); ex=re.findall(r'^export\(([^)]+)\)',ns,re.M); s3=['.'.join(x) for x in re.findall(r'^S3method\(([^,]+),([^)]*)\)',ns,re.M)]
rs=sorted((p/'R').glob('*.R')); defs=collections.Counter(m.strip('`') for f in rs for m in re.findall(r'^\s*([.\w]+|`[^`]+`)\s*<-\s*function\s*\(',f.read_text(),re.M)); aliases={m for f in (p/'man').glob('*.Rd') for m in re.findall(r'\\alias\{([^}]+)\}',f.read_text())}
record('export count and uniqueness',len(ex)==len(set(ex))==71,len(ex)); record('S3 count and uniqueness',len(s3)==len(set(s3))==32,len(s3))
record('export definitions',set(ex)<=defs.keys(),sorted(set(ex)-defs.keys())); record('S3 definitions',set(s3)<=defs.keys(),sorted(set(s3)-defs.keys())); record('export aliases',set(ex)<=aliases,sorted(set(ex)-aliases)); record('duplicate detected definitions',all(n==1 for n in defs.values()),[k for k,v in defs.items() if v>1]); record('R source count',len(rs)==11,len(rs)); record('R delimiter heuristic',all(balanced(f.read_text()) for f in rs),[f.name for f in rs if not balanced(f.read_text())]); record('manual count',len(list((p/'man').glob('*.Rd')))==9); record('vignette count',len(list((p/'vignettes').glob('*.Rmd')))==6); record('original test count',len(list((p/'tests/testthat').glob('test-*.R')))==8); record('44 original blocks',len(list(csv.DictReader((a/'original_44_blocks.csv').open())))==44); record('14 gate records',len(list(csv.DictReader((a/'gates.csv').open())))==14); record('version metadata','Version: 0.2.0.9001\n' in (p/'DESCRIPTION').read_text()); record('original manifest preserved',digest(a/'original_manifest.sha256')==base['MANIFEST.sha256']); current=manifest(p/'MANIFEST.sha256'); actual={f.relative_to(p).as_posix() for f in p.rglob('*') if f.is_file() and f!=p/'MANIFEST.sha256'}; record('snapshot manifest coverage',set(current)==actual,sorted(actual^set(current))); record('snapshot manifest hashes',all((p/k).is_file() and digest(p/k)==v for k,v in current.items()),[k for k,v in current.items() if not (p/k).is_file() or digest(p/k)!=v]); print(json.dumps(checks,indent=2)); sys.exit(any(c['status']=='FAIL' for c in checks))
