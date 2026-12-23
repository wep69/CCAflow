from pathlib import Path
import re,csv,hashlib,shutil,json,tarfile,zipfile,subprocess,sys
from urllib.parse import urlsplit,unquote
from bs4 import BeautifulSoup
import fitz
W=Path('/tmp/ccaE'); P=W/'CCAflow';A=P/'audit/12B6E';D=P/'inst/documentation';V=P/'vignettes';O=Path('/mnt/data'); parent=O/'CCAflow_0.9.3.9015_source_12B6D.tar.gz'
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest(); old={k:v for v,k in [l.split('  ',1) for l in (P/'MANIFEST.sha256').read_text().splitlines()]};assert len(old)==1373
# Update current-facing handoff; historical files retain historical versions.
for name in ['README.md','LOCAL_VALIDATION.md','cran-comments.md','inst/environment/README.md']:
 f=P/name;s=f.read_text(); (A/('historical-'+f.name)).write_text(s)
 s=s.replace('0.9.3.9014 (12B.6C)','0.9.3.9016 (12B.6E)').replace('0.9.3.9014_source_12B6C','0.9.3.9016_source_12B6E').replace('0.9.3.9014: pre-validation','0.9.3.9016: pre-validation').replace('0.9.3.9012: not submitted','0.9.3.9016: not submitted').replace('--expected-version=0.9.3.9012','--expected-version=0.9.3.9016').replace('The source-only documentation rendered for 12B.5 remains available','The expanded source-only documentation rendered for 12B.6E is available').replace('and `audit/12B6C/REPORT.md`.','and `audit/12B6E/REPORT.md`.')
 f.write_text(s)
# Historical note in release ledger is not current; mark clearly.
f=D/'RELEASE_STATUS.md';s=f.read_text().replace('40 numbered HTMLs and combined PDF from 12B.5 are preserved source-only conversions','40 numbered HTMLs and combined PDF from 12B.5 were source-only conversions (superseded by 12B.6E)').replace('The 12B.5 portal and PDF remain historical; consolidated publication rendering and reference review are scheduled for 12B.6E.','The 12B.5 portal and PDF were historical during 12B.6D; superseded by 12B.6E.');f.write_text(s)
# Ensure all chapter HTML citations resolve to reference entries; check internal file links, not external URL availability.
htmls=sorted((D/'portal').glob('[0-9][0-9]-*.html'));allkeys=set();missing=[];checked=0; refs_by_chapter=[]
for f in htmls:
 soup=BeautifulSoup(f.read_text(),'html.parser');refs={x['id'][4:] for x in soup.select('[id^="ref-"]')}; keys=set(k for x in soup.select('[data-cites]') for k in x['data-cites'].split());allkeys|=keys;assert keys==refs,(f.name,keys-refs,refs-keys);refs_by_chapter.append(dict(file=f.name,citation_keys=len(keys),reference_entries=len(refs),status='MATCHED'))
for f in (D/'portal').rglob('*.html'):
 soup=BeautifulSoup(f.read_text(),'html.parser')
 for x in soup.select('a[href],img[src]'):
  link=x.get('href',x.get('src')); u=urlsplit(link)
  if u.scheme or u.netloc or not u.path:continue
  checked+=1
  if not (f.parent/unquote(u.path)).exists():missing.append((str(f.relative_to(P)),link))
assert not missing,missing
assert len(htmls)==40 and len(allkeys)==28
with (A/'citation_crosswalk.csv').open('w',newline='') as f:w=csv.DictWriter(f,fieldnames=refs_by_chapter[0]);w.writeheader();w.writerows(refs_by_chapter)
pdfs={}
for f in sorted(D.glob('*.pdf')):
 with fitz.open(f) as doc:
  blanks=[];outside=[]
  for i,p in enumerate(doc,1):
   if not p.get_text().strip() and not p.get_images() and not p.get_drawings():blanks.append(i)
   for b in p.get_text('blocks'):
    if b[0]<-1 or b[1]<-1 or b[2]>p.rect.width+1 or b[3]>p.rect.height+1:outside.append(i);break
  pdfs[f.name]={'pages':len(doc),'blank_pages':blanks,'out_of_page_text_blocks':outside}
assert not any(p['blank_pages'] or p['out_of_page_text_blocks'] for p in pdfs.values()),pdfs
# R, manual, test files remain byte-identical. Verify source code chunks in all Rmd unchanged.
with tarfile.open(parent) as t:
 oldbytes={m.name.removeprefix('CCAflow/'):t.extractfile(m).read() for m in t.getmembers() if m.isfile()}
 for k,v in old.items():assert hashlib.sha256(oldbytes[k]).hexdigest()==v,k
 for k in old:
  if k.startswith(('R/','man/','tests/')):assert sha(P/k)==old[k],k
  if k.startswith('vignettes/') and k.endswith('.Rmd'):
   chunks=lambda s:re.findall(r'^```\{r[^}]*\}\n[\s\S]*?^```',s,re.M)
   assert chunks(oldbytes[k].decode())==chunks((P/k).read_text()),k
ledger=list(csv.DictReader((D/'portal_render_ledger.csv').open()));assert len(ledger)==40 and all(not r['warnings'] for r in ledger)
qa={'bibliographic_identity_matches':28,'DOI_records':24,'institutional_records_without_invented_DOI':4,'records_with_added_fields':9,'bibliography_files_equal':(P/'inst/REFERENCES.bib').read_bytes()==(V/'CCAflow-references.bib').read_bytes(),'cited_distinct_keys':len(allkeys),'html_citation_reference_matches':len(refs_by_chapter),'html_rendered':len(htmls),'html_conversion_warnings':0,'local_file_links_checked':checked,'missing_local_links':missing,'pdfs':pdfs,'R_sources_unchanged':sum(k.startswith('R/') and k.endswith('.R') for k in old),'Rd_topics_unchanged':sum(k.startswith('man/') and k.endswith('.Rd') for k in old),'R_chunks_unchanged':True,'R_available':bool(shutil.which('R')),'Rscript_available':bool(shutil.which('Rscript')),'runtime':'NOT_RUN','visual_review':'selected vignette and cheat sheet pages; not all pages visually inspected'}
(A/'documentation_qa.json').write_text(json.dumps(qa,indent=2))
# update gates/findings without promotion to certified.
for fname in ['findings.csv','gates.csv','roadmap.csv','subphases.csv']:
 with (P/'audit/12B6D'/fname).open() as f: rr=list(csv.DictReader(f))
 for r in rr:
  if fname=='findings.csv' and r['id']=='F13':r['evidencia']='12B.6E: all 28 bibliographic identities matched; 9 records supplemented; all 28 cited in numbered collection. Full field-by-field review and novelty assessment pending.'
  if fname=='findings.csv' and r['id']=='F12':r['evidencia']='12B.6E: 40 expanded HTML chapters and combined 137-page PDF rebuilt, source-only; six legacy sources unchanged; R execution pending.'
  if fname=='gates.csv':
   r['phase']='12B.6E'
   if r['gate']=='G02':r['evidence_or_next_step']='28 record identities matched with external sources; selective field review; novelty and full-text assessment pending.'
   if r['gate']=='G11':r['evidence_or_next_step']='40 expanded source-only HTML chapters, 137-page PDF and 12 quick references rebuilt. R example execution and six legacy renderings pending.'
   if r['gate']=='G12':r['evidence_or_next_step']='Bibliography synchronized, 28/28 cited; metadata field review selective; external engine validation pending.'
  if fname=='subphases.csv' and r['subphase']=='12B.6E':r['state']='PARTIAL_DOCUMENTATION_REBUILT_RUNTIME_PENDING';r['scope']='28 matched bibliography records; selective metadata enrichment, 40 HTMLs, consolidated PDF, 12 quick references; R execution and exhaustive metadata review pending'
 with (A/fname).open('w',newline='') as f:w=csv.DictWriter(f,fieldnames=rr[0]);w.writeheader();w.writerows(rr)
(A/'REPORT.md').write_text(f'''# CCAflow 0.9.3.9016 | 12B.6E\n\nRevisão bibliográfica e harmonização documental. Foram confrontadas as identidades das 28 referências com registros externos (24 DOI e quatro registros institucionais sem DOI atribuído), complementados campos verificáveis de nove registros e preservadas as chaves BibTeX. Os dois BibTeX estão sincronizados. As quatro referências anteriormente não citadas na coleção numerada foram incorporadas em contextos pertinentes, sem alegar implementação dos métodos externos. Cada HTML apresenta apenas as referências citadas no respectivo capítulo. O CSV registra a URL da evidência e o escopo da conferência; não constitui revisão integral de todos os autores/campos ou dos textos completos.\n\nForam reconstruídos 40 HTMLs autocontidos, o PDF de 137 páginas das vinhetas ampliadas e 12 cheatsheets de uma página cada. Verificação de correspondência de citações e referências em 40 HTMLs, {checked} links locais, nenhuma advertência de conversão; inspeção automática de 444 páginas nos quatro PDFs e visual de páginas selecionadas. As 255 figuras de referência Python e os 40 infográficos conceituais foram preservados. As seis vinhetas legadas não foram renderizadas. Portal atual: `inst/documentation/portal/index.html`.\n\nNenhum algoritmo, arquivo R, Rd, teste ou bloco de código R das vinhetas foi modificado. R/Rscript e Scientific Package Builder integral não executados. A documentação é uma edição de leitura, não uma execução de R. G02, G11, G12 e F13 permanecem parciais; G07, G13 e G14 bloqueados. F06 permanece aberto. Próxima: 12B.6F, auditoria e congelamento pré-validação.\n''')
(A/'parent.sha256').write_text(f'{sha(parent)}  {parent.name}\n')
shutil.copy2(P/'audit/12B6D/verify_static.py',A/'verify_static.py');shutil.copy2(W/'cheats.py',A/'rebuild_cheatsheets.py');shutil.copy2(W/'finish.py',A/'finalize_audit.py');shutil.copy2(P/'audit/12B6D/validate_12B6D.R',A/'validate_12B6E.R')
# Manifest: exclude only itself, including audit scripts and sources.
manifest=P/'MANIFEST.sha256'; files=sorted(f for f in P.rglob('*') if f.is_file() and f!=manifest);manifest.write_text(''.join(f'{sha(f)}  {f.relative_to(P).as_posix()}\n' for f in files));assert set(old)<=set(str(f.relative_to(P)) for f in files)
res=subprocess.check_output([sys.executable,str(A/'verify_static.py'),str(P),str(parent)],text=True);(O/'CCAflow_12B6E_static_results.json').write_text(res)
archive=O/'CCAflow_0.9.3.9016_source_12B6E.tar.gz'
with tarfile.open(archive,'w:gz') as t:t.add(P,arcname='CCAflow')
with tarfile.open(archive) as t:
 members={m.name.removeprefix('CCAflow/'):m for m in t.getmembers() if m.isfile()};assert len(members)==len(files)+1
 for f in files:assert hashlib.sha256(t.extractfile(members[str(f.relative_to(P))]).read()).hexdigest()==sha(f),f
for src,dest in [('REPORT.md','relatorio.md'),('bibliography_review.csv','bibliography_review.csv'),('citation_crosswalk.csv','citation_crosswalk.csv'),('documentation_qa.json','documentation_qa.json'),('findings.csv','findings.csv'),('gates.csv','gates.csv'),('roadmap.csv','roadmap.csv'),('subphases.csv','subphases.csv'),('validate_12B6E.R','validate_12B6E.R')]:shutil.copy2(A/src,O/('CCAflow_12B6E_'+dest))
for f in ['vignettes','cheatsheets']:shutil.copy2(D/f'CCAflow_{f}.pdf',O/f'CCAflow_12B6E_{f}.pdf')
shutil.copy2(D/'portal/01-foundations-to-advanced-tutorial.html',O/'CCAflow_12B6E_integrative_tutorial.html');shutil.copy2(V/'CCAflow-references.bib',O/'CCAflow_12B6E_references.bib')
z=O/'CCAflow_12B6E_documentacao_testes_gates.zip'
with zipfile.ZipFile(z,'w',compression=zipfile.ZIP_DEFLATED) as zz:
 for f in sorted(set(list(D.rglob('*'))+list(V.rglob('*'))+list(A.rglob('*'))+list((P/'man').rglob('*')))):
  if f.is_file():zz.write(f,f.relative_to(P))
 zz.write(O/'CCAflow_12B6E_static_results.json','audit/12B6E/static_results.json')
with zipfile.ZipFile(z) as zz:assert zz.testzip() is None;print('ZIP entries',len(zz.namelist()))
print(json.dumps(qa,indent=2));print(res);print('archive bytes',archive.stat().st_size,'zip bytes',z.stat().st_size)
