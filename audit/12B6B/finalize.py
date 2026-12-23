from pathlib import Path
import csv,hashlib,tarfile,json,re,shutil,sys
r=Path('.'); a=r/'audit/12B6B'; old=r/'audit/12B6A'; dest=Path('/mnt/data'); parent=dest/'CCAflow_0.9.3.9012_source_12B6A.tar.gz'; sha=lambda b:hashlib.sha256(b).hexdigest()
with tarfile.open(parent) as t: original={m.name.split('/',1)[1]:t.extractfile(m).read() for m in t.getmembers() if m.isfile()}
manifest=dict((x.split('  ',1)[1],x.split('  ',1)[0]) for x in original['MANIFEST.sha256'].decode().splitlines());assert set(original)-{'MANIFEST.sha256'}==set(manifest) and all(sha(original[k])==v for k,v in manifest.items())
(a/'parent.sha256').write_text(sha(parent.read_bytes())+'  '+parent.name+'\n')
for name in ['DESCRIPTION','README.md','LOCAL_VALIDATION.md','inst/documentation/RELEASE_STATUS.md']:
 p=r/name;s=p.read_text().replace('0.9.3.9012','0.9.3.9013');s=s.replace('0.9.3.9013 (12B.6A)','0.9.3.9013 (12B.6B)').replace('0.9.3.9013_source_12B6A','0.9.3.9013_source_12B6B');
 if name=='README.md':s=s.replace('`audit/12B6A/REPORT.md`','`audit/12B6B/REPORT.md`',1)
 if name!='DESCRIPTION':s+='\n**12B.6B:** See `inst/documentation/INFERENCE_POLICY.md` (source tree). Bootstrap bounds remain exploratory, with explicit unverified coverage and raw domain flags; the independent Gaussian reference study does not certify population-root intervals. R runtime validation pending.\n'
 p.write_text(s)
p=r/'NEWS.md';p.write_text('# CCAflow 0.9.3.9013 (12B.6B)\n\n- Explicitly label exploratory bootstrap bounds, unverified nominal coverage and raw domain violations; retain matched-axis masking.\n- Add independent Gaussian interval comparison and distinct conditional holdout correlation example. F06 remains partial.\n\n'+p.read_text())
# Mark the historical portal as a source-only conversion, not rebuilt in this stage.
p=r/'inst/documentation/portal/index.html';s=p.read_text();s=s.replace('0.9.3.9012','0.9.3.9013');p.write_text(s)
for name in ['findings.csv','gates.csv','roadmap.csv','subphases.csv']:
 rows=list(csv.DictReader((old/name).open()));fields=list(rows[0]);
 for row in rows:
  if name=='findings.csv' and row['id']=='F06':row['estado']='PARTIAL';row['evidencia']='12B.6B: independent Gaussian comparison confirms poor percentile/basic/subsampling root coverage; BCa tail resolution failure; explicit unverified coverage/domain flags and scoped holdout example; R pending.';row['acao']='Keep root intervals exploratory; validate in R; research calibrated null/tied and simultaneous intervals before any nominal coverage claim.'
  if name=='gates.csv':
   row['phase']='12B.6B'
   if row['gate'] in ['G03','G06','G08','G11']:row['evidence_or_next_step']+=' 12B.6B: independent 800-dataset reference and explicit interval policy; F06 remains partial; R pending.'
  if name=='subphases.csv' and row['subphase']=='12B.6B':row['state']='PARTIAL_SOURCE_POLICY_RUNTIME_PENDING';row['scope']='Exploratory interval policy and independent Gaussian sensitivity experiment; nominal population-root coverage not established'
 with (a/name).open('w',newline='') as f:w=csv.DictWriter(f,fieldnames=fields);w.writeheader();w.writerows(rows)
shutil.copy(old/'verify_static.py',a/'verify_static.py')
s=(old/'validate_12B6A.R').read_text().replace('12B6A','12B6B');s+='\nsource(file.path(root,"inst","extdata","holdout_inference_12B6B.R"))\n';(a/'validate_12B6B.R').write_text(s)
(a/'REPORT.md').write_text('''# CCAflow 0.9.3.9013 | 12B.6B

Escopo: F06, política de cobertura. As raízes clássicas são valores singulares não negativos. Raízes nulas estão na fronteira e raízes repetidas não identificam eixos individuais. Distância amostral não certifica separação populacional. A função `cca_bootstrap_ci` mantém a assinatura, os limites mínimos e as estimativas exploratórias; acrescenta `nominal_coverage_verified=FALSE`, `reference_weak_axis` (gap diagnóstico 0,05), `bounds_outside_domain` e `claim_scope`. Intervalos básicos não são truncados. O alinhamento continua mascarando eixos fracos. As legendas e 15 linhas condicionais da matriz de capacidades foram atualizadas. Não foram acrescentados BCa ou subamostragem à API pública.

## Simulação independente
800 conjuntos gaussianos, quatro cenários, n=120/240, 100 repetições por combinação, p=6, q=5, 199 reamostragens por conjunto e método de reamostragem. Comparação pareada de percentil, básico, BCa diagnóstico e duas subamostragens sem reposição (m=floor(n^0.70) e floor(n^0.85)); BCa usa jackknife, sem extrapolar quantis fora de [1/(B+1), B/(B+1)] ou através de polos. Os limites brutos são preservados; cobertura condicional aos resultados disponíveis, denominadores, intervalos Wilson para proporções Monte Carlo e limites extremos considerando falhas estão no CSV. Estes limites extremos não são ICs. Não houve calibração simultânea. A amostra externa independente de 240 observações em cada repetição permite avaliar separadamente Fisher aproximado para a correlação assinada das direções fixadas no treinamento, condicional ao treinamento; não é intervalo da raiz ótima. A resolução de 199 reamostragens é limitada para BCa; ausência de resultado não demonstra invalidade universal do método. Não há regra automática de escolha de m. A simulação não certifica métodos R, dependência, não normalidade, dimensões elevadas ou delineamentos complexos.

No n=240, primeira raiz: cobertura percentílica 0%, 83%, 77%, 39% nos cenários nulo, esparso, moderado e repetido; básico 12%, 87%, 78%, 77%. BCa produziu respectivamente 0, 17, 3 e 1 intervalos disponíveis de 100. Subamostragem mostrou sensibilidade a m; nenhuma alternativa demonstrou cobertura geral de 95%. Fisher externo teve 93–97% nas oito combinações (outro estimando). A comparação não é uma recomendação universal; 100 repetições por célula limitam precisão.

Referências metodológicas verificadas: Winkler et al. (2020), https://doi.org/10.1016/j.neuroimage.2020.117065 ; Penn State STAT 505, https://online.stat.psu.edu/stat505/Lesson05 (Fisher). Ver também Hall, Lee, Park e Paul, trabalho sobre bootstrap que respeita empates de autovalores (analogia espectral, não validação para CCA): https://anson.ucdavis.edu/~debashis/techrep/tie_hall-lee-park-paul-rev.pdf .

Três testes R novos e exemplo de associação externa foram escritos, não executados. R/Rscript ausentes; Scientific Package Builder integral não executado. HTML e PDF das vinhetas da 12B.5 não reconstruídos. O achado F06 permanece parcial; liberação bloqueada. Próxima: 12B.6C, revisão semântica de três exemplos contrastantes por função.
''')
# Preserve previous files and explicitly record actual changes.
files={str(p.relative_to(r)):p for p in r.rglob('*') if p.is_file()};changed=sorted(k for k in original if k!='MANIFEST.sha256' and sha(files[k].read_bytes())!=sha(original[k]));assert set(original)<=set(files)
(a/'change_inventory.json').write_text(json.dumps({'modified_previous':changed,'removed_previous':[],'parent':parent.name,'R_runtime':'NOT_RUN'},indent=2))
files={str(p.relative_to(r)):p for p in r.rglob('*') if p.is_file() and p.name!='MANIFEST.sha256'};(r/'MANIFEST.sha256').write_text(''.join(f'{sha(p.read_bytes())}  {k}\n' for k,p in sorted(files.items())))
