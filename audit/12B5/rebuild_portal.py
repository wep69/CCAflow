from pathlib import Path
import sys,re,html,subprocess,shutil,json,csv,concurrent.futures,os
import cairosvg,fitz
W=Path(os.environ.get('CCAFLOW_DOC_WORKDIR','/mnt/data/work11CDE')); P=W/'CCAflow'; V=P/'vignettes'; D=P/'inst/documentation'; H=D/'portal'; T=W/'render'; T.mkdir(exist_ok=True); H.mkdir(exist_ok=True)
files=sorted(V.glob('[0-9][0-9]-*.Rmd')); assert len(files)==40
bib=V/'CCAflow-references.bib'; assert bib.is_file()
style='''body{max-width:960px;margin:0 auto;padding:2rem 2rem 4rem;color:#223547;background:#fff;font:17px/1.6 system-ui,sans-serif}h1,h2,h3{color:#16324b;line-height:1.2}h1{border-bottom:3px solid #137c72;padding-bottom:.45em}a{color:#236b9b}pre{background:#f2f6f9;padding:1rem;overflow:auto;border-radius:6px;font-size:.88em}code{font-family:Consolas,monospace}img,svg{max-width:100%;height:auto}figure{margin:1.5em 0}figcaption{color:#526574;font-size:.9em}blockquote{border-left:3px solid #137c72;padding-left:1em;color:#536575}table{border-collapse:collapse;width:100%}td,th{padding:.5em;border-bottom:1px solid #dce5ec;text-align:left}nav{background:#f3f7fa;padding:1em;border-radius:8px}math[display=block]{overflow:auto} .notice{background:#fff2e8;border-left:4px solid #b65d28;padding:1em} @media(max-width:600px){body{padding:1em;font-size:16px}}'''
(T/'style.css').write_text(style)
# R Markdown source-only conversion: strip YAML and hidden setup, turn R fences into ordinary R code.
def clean(source):
 source=re.sub(r'\A---\n.*?\n---\s*','',source,count=1,flags=re.S)
 source=re.sub(r'```\{r setup[^}]*\}\n.*?\n```\s*','',source,flags=re.S)
 source=re.sub(r'```\{r[^}]*\}', '```r',source)
 return source
records=[]; combined=[]
for j,f in enumerate(files,1):
 s=f.read_text(); title=re.search(r'^title:\s*"(.*?)"',s,re.M).group(1); img=V/'figures/infographics'/f'{f.stem}.svg'; assert img.is_file(),img
 rel=img.relative_to(V).as_posix(); marker=f'![Conceptual workflow and interpretation guardrail for {title}.]({rel})'
 if marker not in s:
  # Insert following the development note, before first heading.
  pos=s.index('\n## '); s=s[:pos]+'\n\n'+marker+'\n'+s[pos:]; f.write_text(s)
 md=clean(s); mdpath=T/f'{f.stem}.md'; mdpath.write_text(md)
 # Include original source and a note about the rendering approach in the standalone document.
 records.append((j,title,f,mdpath,img))
 # Vector PDF images for LaTeX, preserving editable SVG sources separately.
 pdfimg=T/f'{f.stem}.pdf';cairosvg.svg2pdf(url=str(img),write_to=str(pdfimg))
 md=re.sub(r'\n## References\s*\Z','',md)
 md=md.replace(rel,str(pdfimg))
 # Promote each vignette to a chapter, retain internal headings below it.
 md=re.sub(r'(?m)^(#{1,5}) ',lambda m:'#'+m.group(1)+' ',md)
 combined.append(f'\\newpage\n\n# {j:02d}. {title}\n\n{md}\n')

def htmlrender(r):
 j,title,f,mdpath,img=r; out=H/(f.stem+'.html'); cmd=['pandoc',str(mdpath),'--from=markdown','--to=html5','--standalone','--embed-resources','--mathml','--citeproc','--bibliography',str(bib),'--metadata',f'title={title}','--metadata','lang=en','--resource-path',str(V),'--css',str(T/'style.css'),'--toc','--output',str(out)]; p=subprocess.run(cmd,capture_output=True,text=True)
 if p.returncode:raise RuntimeError(p.stderr)
 return dict(number=j,title=title,file=out.name,source=f.name,bytes=out.stat().st_size,embedded_svg=('<svg ' in out.read_text() or 'data:image/svg+xml' in out.read_text()),warnings=p.stderr.strip(),R_execution='NOT_RUN')
with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool: ledger=list(pool.map(htmlrender,records))
assert all(x['embedded_svg'] for x in ledger),[(x['number'],x['embedded_svg']) for x in ledger]
with (D/'portal_render_ledger.csv').open('w') as f:w=csv.DictWriter(f,fieldnames=ledger[0]);w.writeheader();w.writerows(ledger)
print('HTML rendered',len(ledger),'warnings',sum(bool(x['warnings']) for x in ledger),flush=True)
# Offline index: all local resources can be reached without network access.
rows=''.join(f'<li><a href="{html.escape(x["file"])}">{x["number"]:02d}. {html.escape(x["title"])}</a></li>' for x in ledger)
index=f'''<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>CCAflow scientific documentation</title><style>{style}</style></head><body><h1>CCAflow scientific documentation</h1><p>Development snapshot 0.9.3.9011 | 40 English-language vignettes, 255 independent-reference atlas figures, 12 quick references and 40 conceptual infographics.</p><div class="notice"><strong>Validation status:</strong> Source-only conversion with Pandoc. R code has not been executed. The six legacy Rmd vignettes are preserved in the package but are not included in these 40 rendered documents. The atlas is based on archived Python reference simulations; the diagrams are conceptual.</div><h2>Downloads and reference material</h2><p><a href="../RELEASE_STATUS.md">Current release status and safeguards</a></p><ul><li><a href="../CCAflow_vignettes.pdf">Combined vignette PDF</a></li><li><a href="../CCAflow_atlas.pdf">Atlas (255 pages)</a> · <a href="../atlas/index.csv">figure index</a></li><li><a href="../CCAflow_cheatsheets.pdf">Quick references (12 pages)</a></li><li><a href="../CCAflow_infographics.pdf">Conceptual infographics (40 pages)</a></li><li><a href="../infographic_index.csv">Infographic index</a></li><li><a href="../portal_render_ledger.csv">Rendering ledger</a></li></ul><h2>Learning pathway</h2><ol style="list-style:none;padding-left:0">{rows}</ol><h2>Scientific guardrails</h2><p>Use the original experimental unit; prevent leakage; distinguish association, importance and inference; preserve undefined results and record failed resamples. Null and repeated roots can have poor percentile-bootstrap coverage. Consult the local R validation protocol before interpreting outputs.</p></body></html>'''
(H/'index.html').write_text(index)
# Combined PDF, source-only, with vector graphics and math typeset by XeLaTeX.
header=T/'header.tex';header.write_text(r'''\usepackage{fvextra}
\DefineVerbatimEnvironment{Highlighting}{Verbatim}{commandchars=\\\{\},breaklines=true,breakanywhere=true,fontsize=\small}
\setlength{\emergencystretch}{3em}
''')
# Remove trailing References headers (bibliography generated once); avoid full repeated bibliography.
allmd=T/'vignettes.md';allmd.write_text('''# Reading this document\n\nDevelopment snapshot 0.9.3.9011. This source-only edition was rendered with Pandoc, not knitr. All R code is shown without execution. Conceptual infographics are not R plots. References are consolidated at the end. Six legacy vignettes remain in the package sources and are not included in this collection.\n\n'''+ '\n'.join(combined)+'\n\n# References\n\n::: {#refs}\n:::\n')
out=D/'CCAflow_vignettes.pdf'; cmd=['pandoc',str(allmd),'--from=markdown','--pdf-engine=xelatex','--standalone','--citeproc','--bibliography',str(bib),'--metadata','title=CCAflow: Foundations to advanced scientific workflows','--metadata','subtitle=Source-only collection of 40 English vignettes','--metadata','lang=en','--toc','--toc-depth=1','-V','geometry:margin=22mm','-V','fontsize=11pt','-V','colorlinks=true','-V','mainfont=DejaVu Serif','-V','monofont=DejaVu Sans Mono','--include-in-header',str(header),'--output',str(out)]
p=subprocess.run(cmd,capture_output=True,text=True,timeout=180); (D/'pdf_render_log.txt').write_text(p.stdout+'\n'+p.stderr); print('PDF return',p.returncode,p.stderr[-2000:],flush=True)
if p.returncode: raise RuntimeError(p.stderr)
with fitz.open(out) as d: print('PDF pages',len(d),'TOC entries',len(d.get_toc()),flush=True); d[0].get_pixmap().save(str(W/'vignettes_sample0.png')); d[min(4,len(d)-1)].get_pixmap().save(str(W/'vignettes_sample4.png')); d[-2].get_pixmap().save(str(W/'vignettes_sample_end.png'))
