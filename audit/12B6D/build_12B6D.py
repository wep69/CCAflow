from pathlib import Path
import csv,re,shutil,hashlib,json,subprocess,tarfile,zipfile,sys,concurrent.futures
W=Path('/tmp/cca12b6d'); P=W/'CCAflow'; V=P/'vignettes'; D=P/'inst/documentation'; A=P/'audit/12B6D'; A.mkdir(exist_ok=True); O=Path('/mnt/data'); parent=O/'CCAflow_0.9.3.9014_source_12B6C.tar.gz'
# Verify parent before editing (the input tree must be freshly extracted).
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
manifest=P/'MANIFEST.sha256'
oldmanifest={line.split('  ',1)[1]:line.split('  ',1)[0] for line in manifest.read_text().splitlines() if line}
assert all((P/k).is_file() and sha(P/k)==v for k,v in oldmanifest.items())
files=sorted(V.glob('[0-9][0-9]-*.Rmd')); assert len(files)==40
rows=list(csv.DictReader((P/'inst/examples/12B6C/case_catalog.csv').open())); assert len(rows)==498
atlas=list(csv.DictReader((D/'atlas/index.csv').open())); assert len(atlas)==255
records={}
for l in (W/'chapters.txt').read_text().splitlines():
 if l.startswith('29|'): l=l.replace('$|\\ell_{jk}|','$\\lvert\\ell_{jk}\\rvert')
 n,fn,quick,foundation,decision,exercise=l.split('|'); records[int(n)]=(fn,quick,foundation,decision,exercise)
assert set(records)==set(range(2,41))
# Source-only preview, not replacement of the previous audited portal or PDF.
H=D/'preview-12B6D'; H.mkdir(exist_ok=True)
I=[]; C=[]; outputs=[]
# preserve existing source and illustrations, and update the development status.
for i,f in enumerate(files,1):
 old=f.read_text(); s=old.replace('**Development status (0.9.3.9011).**','**Development status (0.9.3.9015).**')
 assert 'eval = FALSE' in s
 if i==1:
  add=(W/'integrative.txt').read_text()
  s=s.replace('## Learning path: from foundations to advanced workflows',add+'## Learning path: from foundations to advanced workflows',1)
  quick='all'; fn='integrative'; cs=[]
 else:
  fn,quick,foundation,decision,exercise=records[i]
  cs=[r for r in rows if r['function']==fn]; assert len(cs)==3
  def cell(x):return x.replace('|','\\|').replace('\n',' ')
  table='\n| Case ID | Teaching purpose from the curated manual | Source topic and line | Execution profile |\n|---|---|---|---|\n'
  for r in cs:
   table+=f"| `{r['case_id']}` | {cell(r['purpose'])} | `{r['topic']}.Rd:{r['line']}` | {cell(r['profile'])} |\n"
   C.append(dict(vignette=f.name,case_id=r['case_id'],function=fn,purpose=r['purpose'],topic=r['topic'],line=r['line'],profile=r['profile'],script=r['script'],expected=r['expected'],runtime='NOT_RUN'))
  linktext=f'Quick reference: `documentation/cheatsheets/{quick}.md` in the installed package. The complete catalogue and topic runner are under `examples/12B6C`. Run each selected case in its topic context; the catalogue also records prerequisites, expected outcomes and source code. Optional and rejection cases require their stated conditions. These examples are source-reviewed, not executed here.'
  add=f'''## Mathematical and methodological foundations\n\n{foundation}\n\n## Decision framework and interpretation\n\n{decision}\n\n## Worked reasoning exercise\n\n{exercise}\n\n## Three contrasting manual contexts\n\n{table}\n{linktext}\n\n'''
  s=s.replace('## Further reading',add+'## Further reading',1)
 # replace misleading wording in integrator's preexisting reading path
 s=s.replace('for a runnable example.', 'for an R example to validate locally.')
 f.write_text(s)
 title=re.search(r'^title:\s*"(.*?)"',s,re.M).group(1)
 figs=re.findall(r'!\[[^\]]*\]\(([^)]+)\)',s)
 assert len(figs)>=1 and all((V/x).is_file() for x in figs)
 assert re.search(r'^## References\s*$',s,re.M)
 I.append(dict(number=i,file=f.name,title=title,words_before=len(old.split()),words_after=len(s.split()),added_words=len(s.split())-len(old.split()),primary_function=fn,curated_cases=len(cs),quick_reference=quick,conceptual_figures=len(figs),R_chunks=len(re.findall(r'^```\{r',s,re.M))-1,R_execution='NOT_RUN'))
# Mark old render as historical; keep original PDF/portal files intact.
release=D/'RELEASE_STATUS.md'; s=release.read_text().replace('0.9.3.9014:','0.9.3.9015:')
s+='\n**12B.6D:** The 40 numbered English vignette sources were expanded. The separate `preview-12B6D` HTML collection is a source-only reading edition. The 12B.5 portal and PDF remain historical; consolidated publication rendering and reference review are scheduled for 12B.6E. The six legacy sources remain unchanged. No R execution or coverage certification.\n'; release.write_text(s)
(P/'DESCRIPTION').write_text((P/'DESCRIPTION').read_text().replace('Version: 0.9.3.9014','Version: 0.9.3.9015',1))
(P/'NEWS.md').write_text('# CCAflow 0.9.3.9015 (12B.6D)\n\n- Expand all 40 numbered English vignette sources with topic-specific foundations, interpretation, exercises and curated manual case references.\n- Add a separate source-only HTML reading edition and a local R syntax-check protocol. No estimator, API, manual or inference policy changes; runtime remains pending.\n\n'+(P/'NEWS.md').read_text())
# Source-only rendering with math and embedded figures; no knitr execution.
css=H/'style.css';css.write_text('body{max-width:900px;margin:auto;padding:2rem;color:#203448;background:#fff;font:17px/1.6 system-ui,sans-serif}h1,h2,h3{color:#173c56;line-height:1.25}h1{border-bottom:3px solid #207d73;padding-bottom:.5em}a{color:#145b86}table{border-collapse:collapse;width:100%}td,th{padding:.55em;border-bottom:1px solid #cddbe3;text-align:left;vertical-align:top}pre{padding:1em;background:#eef3f5;overflow:auto}img,svg{max-width:100%;height:auto}figure{margin:1.4em 0}figcaption{font-size:.9em;color:#4e6373}nav{background:#f1f5f7;padding:1rem}math[display=block]{overflow:auto} @media(max-width:650px){body{padding:.8rem;font-size:15px}}')
def render(f):
 s=f.read_text();title=re.search(r'^title:\s*"(.*?)"',s,re.M).group(1)
 s=re.sub(r'\A---\n.*?\n---\s*','',s,count=1,flags=re.S)
 s=re.sub(r'```\{r setup[^}]*\}\n.*?\n```\s*','',s,flags=re.S)
 s=re.sub(r'```\{r[^}]*\}','```r',s)
 md=W/(f.stem+'.md');md.write_text(s)
 out=H/(f.stem+'.html')
 cmd=['pandoc',str(md),'--from=markdown','--to=html5','--standalone','--embed-resources','--mathml','--citeproc','--bibliography',str(V/'CCAflow-references.bib'),'--metadata',f'title={title}','--metadata','lang=en','--resource-path',str(V),'--css',str(css),'--toc','--output',str(out)]
 p=subprocess.run(cmd,capture_output=True,text=True,timeout=90)
 assert p.returncode==0,(f.name,p.stderr)
 html=out.read_text(); assert ('<svg ' in html or 'data:image/svg+xml' in html)
 return dict(source=f.name,html=out.name,bytes=out.stat().st_size,embedded_figure=True,warnings=p.stderr.strip(),R_execution='NOT_RUN')
with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool: outputs=list(pool.map(render,files))
assert len(outputs)==40
from html import escape
(H/'index.html').write_text('<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width"><title>CCAflow 12B.6D reading edition</title><link rel="stylesheet" href="style.css"></head><body><h1>CCAflow 12B.6D reading edition</h1><p>Version 0.9.3.9015. Source-only reading edition: R examples have not been executed. Consolidated documentation and bibliography review remain pending. Figures are conceptual; reference atlas results were independently simulated in Python.</p><p>Open any chapter offline.</p><ol>'+''.join(f'<li><a href="{escape(x["html"])}">{escape(y["title"])}</a></li>' for x,y in zip(outputs,I))+'</ol><p>Prior atlas, cheatsheets and consolidated PDF remain in the main documentation directory.</p></body></html>')
def writecsv(path, data):
 with path.open('w',newline='',encoding='utf-8') as f:
  w=csv.DictWriter(f,fieldnames=list(data[0]));w.writeheader();w.writerows(data)
writecsv(A/'vignette_inventory.csv',I);writecsv(A/'case_crosswalk.csv',C);writecsv(A/'render_ledger.csv',outputs)
for nm in ('findings','gates','roadmap','subphases'):
 data=list(csv.DictReader((P/f'audit/12B6C/{nm}.csv').open()))
 for row in data:
  if nm=='findings' and row['id']=='F12': row['evidencia']='12B.6D: 40 numbered vignette sources expanded and rendered as source-only HTML; six legacy sources unchanged; no R execution.'
  if nm=='gates':
   row['phase']='12B.6D'
   if row['gate']=='G11': row['evidence_or_next_step']+=' 12B.6D: expanded 40 sources; separate HTML reading edition; R execution and final PDF pending.'
  if nm=='subphases' and row['subphase']=='12B.6D': row['state']='PARTIAL_SOURCE_EXPANDED_RUNTIME_PENDING';row['scope']='40 expanded English sources and source-only HTML reading edition; R validation and consolidated PDF pending'
 writecsv(A/f'{nm}.csv',data)
(A/'parent.sha256').write_text(f'{sha(parent)}  {parent.name}\n')
shutil.copy2(W/'chapters.txt',A/'chapter_expansions.txt');shutil.copy2(W/'integrative.txt',A/'integrative_expansion.md');shutil.copy2(W/'build.py',A/'build_12B6D.py')
(A/'validate_12B6D.R').write_text('''# Local source syntax check; not a substitute for execution or R CMD check.
args <- commandArgs(trailingOnly=TRUE)
if (length(args)!=1L) stop("Usage: Rscript validate_12B6D.R PATH_TO_EXTRACTED_CCAflow")
root <- normalizePath(args[1], mustWork=TRUE)
files <- sort(list.files(file.path(root,"vignettes"), pattern="^[0-9][0-9]-.*[.]Rmd$", full.names=TRUE))
stopifnot(length(files)==40L)
if (!requireNamespace("knitr",quietly=TRUE)) stop("Install knitr for local source extraction.")
ledger <- lapply(files,function(f){
  tmp <- tempfile(fileext=".R")
  result <- tryCatch({knitr::purl(f,output=tmp,documentation=0L,quiet=TRUE);parse(file=tmp);"PARSED_NOT_EXECUTED"},error=function(e) paste("ERROR",conditionMessage(e)))
  unlink(tmp);data.frame(file=basename(f),status=result)
})
ledger <- do.call(rbind,ledger); print(ledger,row.names=FALSE)
utils::write.csv(ledger,"CCAflow_12B6D_parse_ledger.csv",row.names=FALSE)
if (any(ledger$status!="PARSED_NOT_EXECUTED")) quit(status=1L)
''')
# Record source preservation, evidence of correct index and math/citations, not scientific certification.
assert len(C)==117 and len(set(c['case_id'] for c in C))==117
assert all((P/'inst/examples/12B6C'/c['script']).exists() for c in C)
keys=set(re.findall(r'^@\w+\s*\{([^,]+),',(V/'CCAflow-references.bib').read_text(),re.M)); missing=set()
for f in files:
 missing.update(set(re.findall(r'(?<![\w])@([A-Za-z][A-Za-z0-9_:-]+)',f.read_text()))-keys)
# Existing references should resolve; capture rather than hide any finding.
qa={'numbered_sources':40,'legacy_sources_preserved':6,'words_before':sum(x['words_before'] for x in I),'words_after':sum(x['words_after'] for x in I),'words_added':sum(x['added_words'] for x in I),'integrative_words_before':I[0]['words_before'],'integrative_words_after':I[0]['words_after'],'themes_expanded':39,'curated_case_references':len(C),'rendered_html':len(outputs),'html_warnings':sum(bool(x['warnings']) for x in outputs),'bibliographic_keys_unresolved':sorted(missing),'conceptual_figures_checked':sum(x['conceptual_figures'] for x in I),'prior_atlas_preserved':len(atlas),'cheatsheets_preserved':len(list((D/'cheatsheets').glob('*.md'))),'R_available':bool(shutil.which('R')),'Rscript_available':bool(shutil.which('Rscript')),'R_execution':'NOT_RUN','unchanged_R_sources':sum(k.startswith('R/') and k.endswith('.R') and sha(P/k)==v for k,v in oldmanifest.items()),'unchanged_manual_topics':sum(k.startswith('man/') and k.endswith('.Rd') and sha(P/k)==v for k,v in oldmanifest.items())}
(A/'vignette_qa.json').write_text(json.dumps(qa,indent=2))
report=f'''# CCAflow 0.9.3.9015 | 12B.6D\n\n## Entrega\nAmpliação da vinheta integradora e 39 vinhetas temáticas em inglês. A contagem de palavras por espaços, incluindo código, tabelas e metadados, passou de {qa['words_before']:,} para {qa['words_after']:,} (+{qa['words_added']:,}). A integradora passou de {qa['integrative_words_before']:,} para {qa['integrative_words_after']:,}. Cada uma das 39 temáticas recebeu fundamentos específicos, critérios de interpretação, exercício de raciocínio comentado e três referências a casos do catálogo 12B.6C, totalizando 117 referências a casos. Os 498 casos não foram reexecutados nem recriados. A integradora inclui rotas clássica, regularizada com amostra externa e experimental por médias, distinguindo os estimandos e os resultados da calibração Python de 12B.6B.\n\n## Documentação\n40 HTMLs autocontidos renderizados por Pandoc com matemática MathML, figuras conceituais e referências existentes; {qa['html_warnings']} arquivos com mensagens de conversão. A edição de leitura está em `inst/documentation/preview-12B6D/index.html`. O portal e o PDF consolidados de 12B.5 foram preservados como históricos, para reconstrução em 12B.6E. As seis vinhetas legadas não foram alteradas. O atlas de 255 figuras, os 12 cheatsheets e os 40 diagramas foram preservados. Nenhuma nova figura de resultados em R foi criada.\n\n## Controle\nInventário das vinhetas, rastreabilidade dos 117 casos, ledger de conversão e verificador estático incluídos. Arquivos R e Rd preservados. R e Rscript ausentes; exemplos não executados, nem R CMD build/check. A revisão das 28 referências permanece na 12B.6E; não atribuir cobertura validada a intervalos exploratórios. O Scientific Package Builder integral não foi executado. F11, F12 e F06 permanecem parciais.\n\n## Próxima etapa\n12B.6E: revisão bibliográfica e harmonização documental, reconstrução do portal e PDF consolidados. Liberação bloqueada.\n'''
(A/'REPORT.md').write_text(report)
shutil.copy2(P/'audit/12B6C/verify_static.py',A/'verify_static.py')
# New manifest includes everything except itself; previous manifests and files preserved.
allfiles=sorted(x for x in P.rglob('*') if x.is_file() and x!=manifest)
manifest.write_text(''.join(f'{sha(x)}  {x.relative_to(P).as_posix()}\n' for x in allfiles))
archive=O/'CCAflow_0.9.3.9015_source_12B6D.tar.gz'
with tarfile.open(archive,'w:gz') as t:t.add(P,arcname='CCAflow')
# Re-open resulting archive and verify entire manifest against archived bytes.
with tarfile.open(archive) as t:
 af={m.name.removeprefix('CCAflow/'):m for m in t.getmembers() if m.isfile()}
 assert set(oldmanifest)<=set(af)
 for line in manifest.read_text().splitlines():
  h,k=line.split('  ',1);assert hashlib.sha256(t.extractfile(af[k]).read()).hexdigest()==h,k
 assert set(af)=={x.relative_to(P).as_posix() for x in allfiles}|{'MANIFEST.sha256'}
res=subprocess.check_output([sys.executable,str(A/'verify_static.py'),str(P),str(parent)],text=True)
(O/'CCAflow_12B6D_static_results.json').write_text(res)
for src,dst in [('REPORT.md','relatorio.md'),('vignette_inventory.csv','vignette_inventory.csv'),('case_crosswalk.csv','case_crosswalk.csv'),('render_ledger.csv','render_ledger.csv'),('vignette_qa.json','vignette_qa.json'),('validate_12B6D.R','validate_12B6D.R'),('findings.csv','findings.csv'),('gates.csv','gates.csv'),('roadmap.csv','roadmap.csv'),('subphases.csv','subphases.csv')]:shutil.copy2(A/src,O/f'CCAflow_12B6D_{dst}')
shutil.copy2(H/(files[0].stem+'.html'),O/'CCAflow_12B6D_integrative_tutorial.html')
shutil.copy2(files[0],O/'CCAflow_12B6D_integrative_tutorial.Rmd')
z=O/'CCAflow_12B6D_documentacao_testes_gates.zip'
with zipfile.ZipFile(z,'w',compression=zipfile.ZIP_DEFLATED) as zz:
 for x in sorted(set(list(V.rglob('*'))+list(H.rglob('*'))+list(A.rglob('*'))+[release])):
  if x.is_file():zz.write(x,x.relative_to(P))
 zz.write(O/'CCAflow_12B6D_static_results.json','audit/12B6D/static_results.json')
with zipfile.ZipFile(z) as zz:assert zz.testzip() is None;print('zip entries',len(zz.namelist()))
print(json.dumps(qa,indent=2));print(res);print('archive bytes',archive.stat().st_size,'zip bytes',z.stat().st_size)
