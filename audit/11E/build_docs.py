from pathlib import Path
import csv, math, re, json, html, hashlib, tarfile, zipfile, shutil, textwrap, subprocess, io, sys
import numpy as np
import pandas as pd
import cairosvg, fitz
from xml.etree import ElementTree as ET
BASE=Path('/mnt/data'); WORK=Path(__import__('os').environ.get('CCAFLOW_DOC_WORKDIR',str(BASE/'work11CDE'))); P=WORK/'CCAflow'; DOC=P/'inst'/'documentation'; DOC.mkdir(exist_ok=True)
A=DOC/'atlas'; I=P/'vignettes'/'figures'/'infographics'; C=DOC/'cheatsheets'; H=DOC/'portal';
for d in (A,I,C,H): d.mkdir(parents=True,exist_ok=True)
NAVY='#16324B'; BLUE='#236B9B'; TEAL='#137C72'; ORANGE='#B65D28'; GRAY='#536575'; LIGHT='#E7EEF3'
def esc(s): return html.escape(str(s),quote=True)
def txt(x,y,s,size=18,fill=NAVY,weight='normal',anchor='start'):
 return f'<text x="{x}" y="{y}" font-family="DejaVu Sans,sans-serif" font-size="{size}" fill="{fill}" font-weight="{weight}" text-anchor="{anchor}">{esc(s)}</text>'
def wrapped(x,y,s,width=55,size=19,fill=NAVY,spacing=28,weight='normal'):
 return ''.join(txt(x,y+j*spacing,l,size,fill,weight) for j,l in enumerate(textwrap.wrap(str(s),width,break_long_words=False,break_on_hyphens=False)))
def rect(x,y,w,h,fill,stroke='none',r=0): return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" fill="{fill}" stroke="{stroke}"/>'
def line(x,y,x2,y2,stroke=GRAY,width=1,dash=None): return f'<line x1="{x}" y1="{y}" x2="{x2}" y2="{y2}" stroke="{stroke}" stroke-width="{width}"'+(f' stroke-dasharray="{dash}"' if dash else '')+'/>'
def circle(x,y,r,fill=BLUE,opacity=.7): return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{fill}" opacity="{opacity}"/>'
def svg(body,w=1000,h=630): return f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}"><rect width="100%" height="100%" fill="white"/>{body}</svg>'
def write_svg(path,body,w=1000,h=630): path.write_text(svg(body,w,h)); ET.parse(path)
def pdfbook(paths,out):
 book=fitz.open()
 for f in paths:
  b=cairosvg.svg2pdf(url=str(f)); d=fitz.open(stream=b,filetype='pdf'); book.insert_pdf(d); d.close()
 book.save(str(out),garbage=4,deflate=True); book.close()
# Verification of actual source archive manifest before modifications (external verification performed by main script later).
rows=[]; paths=[]
def chart(title,sub,xlabel,ylabel,xlim,ylim,xt,yt,draw,footer,kind,source,group,n):
 k=len(rows)+1; name=f'A{k:03d}-{kind}.svg'; path=A/name
 x0,y0,x1,y1=120,125,940,505
 X=lambda z:x0+(z-xlim[0])/(xlim[1]-xlim[0])*(x1-x0)
 Y=lambda z:y1-(z-ylim[0])/(ylim[1]-ylim[0])*(y1-y0)
 body=txt(44,45,title,28,NAVY,'bold')+wrapped(44,77,sub,98,16,GRAY,19)
 for t in yt:
  body+=line(x0,Y(t),x1,Y(t),LIGHT)+txt(x0-13,Y(t)+6,f'{t:g}',15,GRAY,anchor='end')
 for t in xt:
  body+=line(X(t),y1,X(t),y1+5,GRAY)+txt(X(t),y1+24,f'{t:g}',15,GRAY,anchor='middle')
 body+=line(x0,y0,x0,y1)+line(x0,y1,x1,y1)+txt((x0+x1)/2,557,xlabel,18,anchor='middle')+f'<g transform="translate(37 {(y0+y1)/2}) rotate(-90)">{txt(0,0,ylabel,18,anchor="middle")}</g>'
 body+=draw(X,Y)+wrapped(44,586,footer,109,14,GRAY,19)
 write_svg(path,body); paths.append(path); rows.append(dict(id=f'A{k:03d}',file=name,kind=kind,source=source,group=group,replicates=n,title=title))
def histdraw(v,bins):
 count,edges=np.histogram(v,bins=bins); ymax=max(count)*1.15+1
 def draw(X,Y):
  return ''.join(rect(X(a)+1,Y(c),max(1,X(b)-X(a)-2),Y(0)-Y(c),BLUE) for a,b,c in zip(edges[:-1],edges[1:],count))+line(X(np.mean(v)),Y(0),X(np.mean(v)),Y(ymax),ORANGE,2,'6 4')
 return ymax,draw

def make_atlas():
 b=pd.read_csv(P/'audit/10B/benchmark_reference_draws.csv',keep_default_na=False); c=pd.read_csv(P/'audit/10C/calibration_reference_draws.csv',keep_default_na=False); l=pd.read_csv(P/'audit/10D/learning_reference_draws.csv',keep_default_na=False)
 for (sc,n,r,j),d in b.groupby(['scenario','n','ridge','component'],sort=True):
  name=f'{sc} | n={n} | ridge={r:g} | root {j}'; s=f'100 independent simulated training datasets; external sample n=500'; truth=d.target.iloc[0]; a=d.training.to_numpy(); e=d.external.to_numpy(); g=a-e
  def draw(X,Y):
   return line(X(-1),Y(-1),X(1),Y(1),GRAY,1,'5 5')+line(X(-1),Y(truth),X(1),Y(truth),TEAL,2,'5 4')+''.join(circle(X(x),Y(y),3.8) for x,y in zip(a,e))
  chart('Training vs external correlation',name+' | '+s,'Training score correlation','External score correlation',(-1,1),(-1,1),[-1,-.5,0,.5,1],[-1,-.5,0,.5,1],draw,f'Python reference, not R output. Diagonal = equality; green dashed = population ordered root ({truth:g}), not the fixed-direction target. Mean external = {e.mean():.3f}.','train-external','10B benchmark_reference_draws.csv',name,len(d))
  ymax,draw=histdraw(g,np.linspace(-2,2,33)); chart('Distribution of training optimism',name+' | '+s,'Training minus external correlation','Replicate count',(-2,2),(0,ymax),[-2,-1,0,1,2],[0,round(ymax/2),math.floor(ymax)],draw,f'Python reference. Orange dashed = mean gap {g.mean():.3f}; negative gaps retained. Paired within each independent replicate.','gap','10B benchmark_reference_draws.csv',name,len(d))
 for (sc,j),d in c.groupby(['scenario','component']):
  name=f'{sc} | root {j}'; truth=d.truth.iloc[0]; q=d.p_closed.to_numpy(); bins=np.linspace(0,1,21); ymax,dr=histdraw(q,bins)
  chart('Closed permutation p-value distribution',name+' | 200 datasets; 199 permutations each','Adjusted p-value','Replicate count',(0,1),(0,ymax),[0,.25,.5,.75,1],[0,round(ymax/2),math.floor(ymax)],lambda X,Y:dr(X,Y)+line(X(.05),Y(0),X(.05),Y(ymax),TEAL,2,'5 4'),f'Python reference. Green dashed = 0.05; orange dashed = mean p-value. Rejection rate = {d.rejected.mean():.3f}.','permutation','10C calibration_reference_draws.csv',name,len(d))
  # All intervals, sorted by point estimate; display 200 without subsampling.
  z=d.sort_values('estimate');
  def dr(X,Y):
   s=line(X(0),Y(truth),X(len(z)+1),Y(truth),TEAL,2,'6 4')
   for i,(_,r) in enumerate(z.iterrows(),1):
    color=BLUE if r.covered else ORANGE;s+=line(X(i),Y(r.lower),X(i),Y(r.upper),color,1.8)+circle(X(i),Y(r.estimate),1.5,color,.9)
   return s
  chart('Bootstrap intervals and population target',name+' | 200 datasets; 199 bootstrap draws each','Replicates sorted by point estimate','Canonical correlation',(0,201),(0,1),[0,50,100,150,200],[0,.25,.5,.75,1],dr,f'Python reference. Green dashed = truth {truth:g}; orange intervals miss truth. Empirical coverage = {d.covered.mean():.3f}; nominal 0.95.','coverage','10C calibration_reference_draws.csv',name,len(d))
 for (n,r),d in l.groupby(['n','ridge']):
  name=f'n={n} | ridge={r:g}'; v=d.external.to_numpy(); ymax,dr=histdraw(v,np.linspace(-1,1,31));
  chart('External association across training samples',name+' | 150 independent training datasets','External first score correlation','Replicate count',(-1,1),(0,ymax),[-1,-.5,0,.5,1],[0,round(ymax/2),math.floor(ymax)],lambda X,Y:dr(X,Y)+line(X(.6),Y(0),X(.6),Y(ymax),TEAL,2,'5 4'),f'Python reference. Mean {v.mean():.3f}; orange dashed = mean, green dashed = population ordered root 0.60.','learning','10D learning_reference_draws.csv',name,len(d))
 assert len(rows)==255,len(rows)
 pd.DataFrame(rows).to_csv(A/'index.csv',index=False)
 pdfbook(paths,DOC/'CCAflow_atlas.pdf')
 print('atlas',len(rows),flush=True)
# Curated three-step content for each diagram, based on the corresponding source vignette.
DIAGRAMS='''Define paired blocks|Choose the estimand|Validate and report|Keep descriptive association separate from inference and prediction.
Identify paired units|Align X and Y by ID|Fit and inspect scores|Matching row counts alone do not establish pairing.
Whiten covariance blocks|SVD of cross-covariance|Recover paired directions|Rank-deficient covariance requires estimable directions.
Check missingness and rank|Fit centering and scaling|Apply stored recipe|Never estimate preprocessing on validation observations.
Estimate covariance|Solve classical CCA|Inspect ordered roots|Wilks inference needs full roots and appropriate assumptions.
Estimator coefficients|Direct score correlations|Separate interpretation tables|A coefficient and a loading are different quantities.
Own-score projection|Opposite-score projection|Joint explained fraction|Nonorthogonal scores invalidate naive sums of squared loadings.
Inspect the full spectrum|Check assumptions|Test retained dimensions|Truncated roots do not justify the full Wilks statistic.
Retain complementary axes|Permute exchangeable units|Apply sequential closure|Do not reuse iid permutations for dependent or residualized data.
Penalize block metrics|Separate objective and scores|Validate externally|The regularized objective is not the observed score correlation.
Estimate sparse direction|Deflate residual block|Recover effective weights|Support of a deflated direction may differ from effective support.
Specify feature groups|Apply group penalty|Compare selected groups|A selected group is not proof of causal relevance.
Estimate resistant scatter|Fit canonical directions|Compare observed scores|Resistance does not eliminate all influence from contamination.
Learn rank map|Handle ties and tails|Apply map to new data|Original-scale linear coefficients may not be meaningful.
Build centered kernels|Estimate feature-space axes|Project new kernels|Feature-space weights are not original-variable coefficients.
Specify latent model|Estimate covariance or posterior|Summarize ordered roots|Posterior axes can be rotationally unidentified.
Define two encoders|Fit paired representations|Preserve signs at prediction|Encoder validation requires external data and engine checks.
Choose common time grid|Fit basis coefficients|Project new curves|Irregular grids require a separate supported transformation.
Specify signed lag|Align paired time rows|Fit and validate in time|Lagged association does not establish causality.
Declare block variable types|Fit latent association|Report observed and latent metrics|Latent roots need not equal observed score correlations.
Align all block IDs|Estimate shared space|Compare block components|MAXVAR objective differs from pairwise canonical roots.
Declare sample and feature modes|Matricize or use tensor engine|Record representation|Flattening is not equivalent to a tensor-constrained estimator.
Fit covariate model on training|Residualize both blocks|Fit CCA of residuals|Linear residual association is not causal identification.
Identify treatment and unit|Record block and replication|Choose experimental estimand|Rows are not automatically independent experimental units.
Compute paired treatment means|Fit CCA on means|Project fixed replicates|Replicates do not independently define clusters of means.
Fit fixed or random effects|Standardize reference population|Analyze adjusted means|Joint uncertainty and complex covariance remain pending.
Build sequential effect spaces|Separate within and between|Fit CCA for chosen effect|Sequential effects depend on order in unbalanced designs.
Calculate direct loadings|Combine retained dimensions|Compare distinct metrics|Weighted squared loads are not a variance decomposition.
Choose metric and threshold|Apply three-state rule|Inspect threshold persistence|Threshold persistence is not bootstrap selection probability.
Rank a fixed variable universe|Aggregate positions or Pareto|Compare agreement|Ties and missing criteria must remain explicit.
Identify sampling units|Generate paired indices|Refit and record failures|Transformed rows cannot replace the original design bootstrap.
Match axes globally|Orient paired signs|Compare subspaces|Close roots can make individual axes unstable.
Recompute criteria in each fit|Align and retain failures|Summarize ranks and selection|Failure bounds are not confidence intervals.
Choose score coordinates|Fit clustering algorithm|Evaluate coverage and stability|Noise exclusion can inflate internal indices.
Select two available axes|Use a single score reference|Separate scores and vectors|Unit circle requires orthogonal score axes.
Select three available axes|Construct empirical regions|Render and export widget|Do not fabricate a missing axis or claim nominal coverage.
Partition by valid units|Tune within training|Evaluate held-out scores|Incomplete fold sets must not win tuning comparisons.
Define agronomic question|Preserve treatment structure|Report association and limits|Synthetic examples do not establish field effectiveness.
Specify population truth|Run replicated scenarios|Report Monte Carlo uncertainty|Percentile intervals can fail at null or repeated roots.
Record provenance and assumptions|Export tables and figures|Retain validation ledger|Unexecuted code is not an empirical result.'''.splitlines()
assert len(DIAGRAMS)==40
V=sorted((P/'vignettes').glob('[0-9][0-9]-*.Rmd'))
def titleof(f): return re.search(r'^title:\s*"(.*?)"',f.read_text(),re.M).group(1)
def infographics():
 ix=[]; fs=[]
 for j,(f,raw) in enumerate(zip(V,DIAGRAMS),1):
  t=titleof(f); parts=raw.split('|'); p=I/f'{j:02d}-{f.stem[3:]}.svg'
  body=rect(0,0,1000,122,NAVY)+txt(42,35,f'CCAFLOW  /  FIELD GUIDE  /  {j:02d}',15,'#A8D8D5','bold')+wrapped(42,73,t,58,27,'white',31,'bold')
  body+=txt(42,168,'SCIENTIFIC WORKFLOW',16,GRAY,'bold')
  for k,s in enumerate(parts[:3]):
   x=42+k*321; body+=rect(x,192,278,216,'#F1F6F8',LIGHT,12)+circle(x+42,233,22,[BLUE,TEAL,BLUE][k],1)+txt(x+42,240,str(k+1),21,'white','bold','middle')+wrapped(x+23,281,s,17,21,NAVY,28,'bold')
   if k<2: body+=line(x+283,300,x+314,300,TEAL,3)+f'<path d="M{x+306} 293 L{x+315} 300 L{x+306} 307" fill="none" stroke="{TEAL}" stroke-width="3"/>'
  body+=rect(42,450,916,116,'#FFF2E8', '#E9C2A5',10)+txt(65,481,'INTERPRETATION GUARDRAIL',16,ORANGE,'bold')+wrapped(65,514,parts[3],83,21,NAVY,26)
  body+=txt(42,606,'Conceptual diagram | Source: CCAflow vignette '+f.stem,14,GRAY)
  write_svg(p,body); fs.append(p); ix.append(dict(number=j,title=t,svg=p.name,vignette=f.name,kind='conceptual',guardrail=parts[3]))
 pd.DataFrame(ix).to_csv(DOC/'infographic_index.csv',index=False)
 pdfbook(fs,DOC/'CCAflow_infographics.pdf'); print('infographics',len(fs),flush=True)
# 12 quick reference sheets; code snippets sourced from the existing Rmds, no new unverified signatures.
GROUPS=[('Foundations and pairing',[2,3,4,5]),('Regularized and sparse estimators',[10,11,12]),('Resistance and nonlinear estimators',[13,14,15]),('Latent and mixed-data models',[16,17,20]),('Structured and multiblock data',[18,19,21,22]),('Experimental designs and covariates',[23,24,25,26,27]),('Importance and redundancy',[6,7,28]),('Selection and consensus ranking',[29,30]),('Inference, bootstrap and alignment',[8,9,31,32,33]),('Clustering and visualization',[34,35,36]),('Validation and simulation',[37,39]),('Applications and publication',[38,40])]
def cheat():
 from reportlab.pdfgen import canvas
 from reportlab.lib.pagesizes import A4
 from reportlab.lib.colors import HexColor
 from reportlab.lib.utils import simpleSplit
 pdf=DOC/'CCAflow_cheatsheets.pdf'; cv=canvas.Canvas(str(pdf),pagesize=A4); W,Hh=A4
 for j,(name,ids) in enumerate(GROUPS,1):
  content=[f'# {name}','', 'Quick reference | CCAflow 0.9.3 development | code not executed in R','']
  cv.setFillColor(HexColor(NAVY));cv.rect(0,Hh-105,W,105,fill=1,stroke=0);cv.setFillColor(HexColor('#FFFFFF'));cv.setFont('Helvetica-Bold',11);cv.drawString(32,Hh-28,f'CCAFLOW  /  QUICK REFERENCE  {j:02d}');cv.setFont('Helvetica-Bold',22);cv.drawString(32,Hh-65,name)
  y=Hh-133; cell=(Hh-188)/len(ids)
  for idx in ids:
   f=V[idx-1]; topic=titleof(f); steps=DIAGRAMS[idx-1].split('|'); source=f.read_text(); code=re.search(r'```\{r\}\n(.*?)\n```',source,re.S); calls=[]
   if code:
    for ln in code.group(1).splitlines():
     if 'cca_' in ln: calls+=re.findall(r'\bcca_\w+\s*\(',ln)
   api=', '.join(dict.fromkeys(x.strip().rstrip('(') for x in calls)); api=api or 'See vignette and help pages.'
   content += [f'## {topic}', '', ' → '.join(steps[:3]), '', '**API:** '+api,'','**Guardrail:** '+steps[3],'',f'Source: `{f.name}`','']
   cv.setFillColor(HexColor(BLUE));cv.setFont('Helvetica-Bold',12);cv.drawString(32,y,topic[:82]); yy=y-19
   for label,string,color in [('Workflow', ' > '.join(steps[:3]),NAVY),('API',api,GRAY),('Guardrail',steps[3],ORANGE)]:
    cv.setFillColor(HexColor(color)); cv.setFont('Helvetica',10)
    for ln in simpleSplit(label+': '+string,'Helvetica',10,W-68):cv.drawString(34,yy,ln);yy-=13
    yy-=3
   if yy<y-cell+5: raise RuntimeError(f'cheat overflow {j} {idx}')
   cv.setStrokeColor(HexColor(LIGHT));cv.line(32,y-cell+10,W-32,y-cell+10);y-=cell
  cv.setFillColor(HexColor(GRAY));cv.setFont('Helvetica',9);cv.drawString(32,35,'Source-only guidance | Check help, design and runtime validation before use.');cv.drawRightString(W-32,35,f'{j}/12');cv.showPage()
  (C/f'{j:02d}.md').write_text('\n'.join(content))
 cv.save(); print('cheatsheets 12',flush=True)
if __name__=='__main__':
 action=sys.argv[1]
 if action=='atlas':make_atlas();cheat()
 elif action=='infographics':infographics()
