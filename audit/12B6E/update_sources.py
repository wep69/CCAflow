from pathlib import Path
import re,csv,shutil
P=Path('/tmp/ccaE/CCAflow'); A=P/'audit/12B6E';A.mkdir(exist_ok=True); V=P/'vignettes'; D=P/'inst/documentation'
b=V/'CCAflow-references.bib'; orig=b.read_text(); shutil.copy2(b,A/'bibliography_before.bib')
urls='''https://www.jstatsoft.org/article/view/v023i12
https://academic.oup.com/biostatistics/article-abstract/10/3/515/293026
https://doi.org/10.1007/s11336-011-9206-8
https://pubmed.ncbi.nlm.nih.gov/24550197/
https://academic.oup.com/biomet/article-abstract/107/3/609/5820553
https://www.jmlr.org/beta/papers/v14/klami13a.html
https://proceedings.mlr.press/v28/andrew13.html
https://doi.org/10.18637/jss.v040.i02
https://journal.r-project.org/articles/RJ-2020-027/index.html
https://ideas.repec.org/a/eee/csdana/v90y2015icp114-131.html
https://pubmed.ncbi.nlm.nih.gov/32451525/
https://www.sciencedirect.com/science/article/pii/S1566253523003615
https://academic.oup.com/biometrics/article/80/4/ujae113/7829051
https://joss.theoj.org/papers/10.21105/joss.03823
https://academic.oup.com/biomet/article-abstract/28/3-4/321/220073
https://pubmed.ncbi.nlm.nih.gov/5681306/
https://www.tandfonline.com/doi/abs/10.1207/s15327752jpa8401_09
https://www.sciencedirect.com/science/article/pii/S1053811920305516
https://www.nature.com/articles/s42003-024-05869-4
https://doi.org/10.1111/j.1467-9868.2010.00740.x
https://pubmed.ncbi.nlm.nih.gov/22247279/
https://orbi.uliege.be/handle/2268/210173
https://doi.org/10.2202/1544-6115.1585
https://journal.r-project.org/articles/RJ-2024-040/
https://www.jmlr.org/beta/papers/v27/25-0196.html
https://link.springer.com/article/10.1007/s00362-026-01853-8
https://www.tandfonline.com/doi/abs/10.1080/01621459.2015.1062383
https://statistics.berkeley.edu/tech-reports/688'''.splitlines()
keys=re.findall(r'@\w+\{([^,]+),',orig); assert len(keys)==len(urls)==28; sources=dict(zip(keys,urls))
updates={'Klami2013BCCA':{'url':sources['Klami2013BCCA']},'Andrew2013DCCA':{'url':sources['Andrew2013DCCA']},'StewartLove1968':{'pages':'160--163'},'SherryHenson2005':{'volume':'84','number':'1','pages':'37--48'},'Meinshausen2010Stability':{'volume':'72','number':'4','pages':'417--473'},'Kolde2012Ranks':{'volume':'28','number':'4','pages':'573--580'},'Winkler2015Blocks':{'volume':'123','pages':'253--268'},'CruzCano2024SurveyCC':{'volume':'16','number':'4','pages':'141--157'},'Fisher2016BootstrapPCA':{'volume':'111','number':'514','pages':'846--860'}}
rows=[]
def fix(m):
 k=m[1];out=m[0];fields=updates.get(k,{})
 for field,val in fields.items():
  assert not re.search(r'^\s*'+field+r'\s*=',out,re.M),(k,field)
  out=out[:-2].rstrip().rstrip(',')+',\n  '+field+' = {'+val+'}\n}'
 doi=re.search(r'^\s*doi\s*=\s*\{([^}]+)\}',out,re.M)
 rows.append(dict(key=k,record_identity='MATCHED',identifier=doi[1] if doi else '',identifier_type='DOI' if doi else 'institutional URL',evidence_url=sources[k],fields_added='; '.join(f'{f}={v}' for f,v in fields.items()),scope='Title and identifier or institutional record matched; added fields checked; not exhaustive field-level or full-text review',date='2026-12-06'))
 return out
s=re.sub(r'@\w+\{([^,]+),\n[\s\S]*?\n\}',fix,orig);assert len(rows)==28
b.write_text(s);(P/'inst/REFERENCES.bib').write_text(s)
add={'10-ridge-shrinkage.Rmd':'For high-dimensional CCA with one low-dimensional block, reduced-rank regression provides a distinct approach [@DonnatTuzhilina2026]. This is literature context, not a claim that the corresponding estimator is implemented by CCAflow.', '21-multiblock.Rmd':'Multiway GCCA extends the RGCCA formulation to tensor-structured blocks [@Gloaguen2022MGCCA]. The internal MAXVAR and matricized helpers must not be described as reproducing this tensor estimator.', '36-visualization-3d.Rmd':'Manual tours provide a way to examine sensitivity to a selected variable through changes in a projection [@Spyrison2020Spinifex]. A geometric tour is not a test of statistical or causal importance.', '19-dynamic-cca.Rmd':'Repeated-measures generalizations of CCA address more complex data structures than two ordinary paired vectors [@Gorecki2026Repeated]. This is an external methodological reference; the fixed-lag CCAflow workflow does not implement those generalizations.'}
files=sorted(V.glob('[0-9][0-9]-*.Rmd'))
for f in files:
 t=f.read_text().replace('Development status (0.9.3.9015)','Development status (0.9.3.9016)')
 if f.name in add:t=t.replace('## Further reading',add[f.name]+'\n\n## Further reading',1);assert add[f.name] in t
 f.write_text(t)
used=set(re.findall(r'@([A-Za-z]\w+)','\n'.join(f.read_text() for f in files)));assert used==set(sources),(used-set(sources),set(sources)-used)
for r in rows:r['cited_in_numbered_vignettes']=sum('@'+r['key'] in f.read_text() for f in files)
with (A/'bibliography_review.csv').open('w',newline='') as f:w=csv.DictWriter(f,fieldnames=rows[0]);w.writeheader();w.writerows(rows)
extra=['Check paired IDs, rank and sampling unit before interpreting roots.','Tune only in training; distinguish penalized objective, observed correlation and effective sparse support.','Do not treat rank, copula or kernel coefficients as original-input linear weights.','Check optional engine and representation; a linear callback is not a trained deep network.','Structured projections require the fitted recipe; generic refits are restricted. MAXVAR is not tensor GCCA.','Mean-level, residualized and repeated rows do not establish exchangeability of original units.','Verify affine score reconstruction for input weights; use joint projection for nonorthogonal scores.','Undefined criteria stay undefined; selection frequencies are conditional on valid fits.','At least 20 valid draws and 90% valid by default. Root intervals are exploratory; nominal coverage is unverified.','Check geometry before using circles; nonorthogonal scores need different interpretations.','External fixed-direction correlation is distinct from the optimal population root. Never tune on holdout data.','Report exact snapshot, engine, failed fits, design and unexecuted checks.']
for j,f in enumerate(sorted((D/'cheatsheets').glob('*.md'))):
 t=f.read_text();(A/('cheatsheet-before-'+f.name)).write_text(t);f.write_text(t.replace('Quick reference | CCAflow 0.9.3 development | code not executed in R','Quick reference | CCAflow 0.9.3.9016 | source-only; R not executed')+'\n\n**Current policy:** '+extra[j]+'\n')
(P/'DESCRIPTION').write_text((P/'DESCRIPTION').read_text().replace('Version: 0.9.3.9015','Version: 0.9.3.9016',1))
(P/'NEWS.md').write_text('# CCAflow 0.9.3.9016 (12B.6E)\n\n- Match 28 bibliography records to external sources, supplement verified fields, cite four previously uncited records with scope caveats, update quick references and rebuild source-only documentation. R execution remains pending.\n\n'+(P/'NEWS.md').read_text())
status=D/'RELEASE_STATUS.md';status.write_text(status.read_text()+'\n**12B.6E:** Current documentation edition 0.9.3.9016: 40 numbered HTML chapters, combined PDF and 12 updated quick references. All 28 shared bibliography records have matched external identities; field-level review is selective. R execution remains pending. Prior preview and atlas remain historical reference materials.\n')
print('bibliography',len(rows),'updated',len(updates),'cited',len(used))
