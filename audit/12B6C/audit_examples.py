from pathlib import Path
import re, collections
r=Path(__file__).resolve().parents[2]
exports=re.findall(r'^export\(([^)]+)\)',(r/'NAMESPACE').read_text(),re.M)
def mask(s):
 out=list(s);q=None;esc=False;comment=False
 for i,c in enumerate(s):
  if comment:
   if c=='\n':comment=False
   else:out[i]=' '
  elif q:
   if c!='\n':out[i]=' '
   if esc:esc=False
   elif c=='\\':esc=True
   elif c==q:q=None
  elif c=='#':comment=True;out[i]=' '
  elif c in "'\"`":q=c;out[i]=' '
 return ''.join(out)
def close(s,i):
 op=s[i];cl={'(':')','{':'}','[':']'}[op];d=1
 for j in range(i+1,len(s)):
  if s[j]==op:d+=1
  elif s[j]==cl:
   d-=1
   if not d:return j
 raise ValueError((op,i,s[i:i+100]))
def calls():
 result=collections.defaultdict(list)
 for p in sorted((r/'man').glob('*.Rd')):
  s=p.read_text(); m=re.search(r'\\examples\{',s)
  if not m:continue
  # Rd example braces, skip R strings/comments
  a=m.end(); mm=mask(s[a:]); end=close('{'+mm,0)-1; ex=s[a:a+end]; masked=mask(ex)
  guards=[]
  for g in re.finditer(r'\\(dontrun|donttest|dontshow)\s*\{',masked): guards.append((g.start(),close(masked,g.end()-1),g[1]))
  for m2 in re.finditer(r'\b('+'|'.join(exports)+r')\s*\(',masked):
   n=m2[1]; e=close(masked,m2.end()-1)+1; call=ex[m2.start():e];line=s[:a+m2.start()].count('\n')+1
   # output extraction line context, assignments and accessor
   context=ex[ex.rfind('\n',0,m2.start())+1:ex.find('\n',e) if ex.find('\n',e)>=0 else len(ex)].strip()
   result[n].append(dict(function=n,topic=p.name,line=line,call=call,context=context,guard=';'.join(g[2] for g in guards if g[0]<=m2.start()<=g[1]) or 'normal',primary=bool(re.search(r'\\alias\{'+n+r'\}',s))))
 return result
if __name__=='__main__':
 c=calls()
 for n in exports:
  a=[x for x in c[n] if x['primary']]; uniq={re.sub(r'\s+','',x['call']):x for x in a};
  if len(uniq)<3:print(n,len(a),len(uniq),[(x['topic'],x['line'],x['context']) for x in a])
 print('total',sum(map(len,c.values())))
