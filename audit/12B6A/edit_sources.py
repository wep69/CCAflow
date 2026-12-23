from pathlib import Path
import re, shutil
r=Path('/tmp/cca6a/CCAflow'); a=r/'audit/12B6A'; a.mkdir(exist_ok=True)
def change(p,fn):
 f=r/p; t=f.read_text(); n=fn(t); assert n!=t,p; f.write_text(n)
version='0.9.3.9012'
change('DESCRIPTION',lambda t:t.replace('Version: 0.9.3.9011','Version: '+version,1))
change('NEWS.md',lambda t:'# CCAflow 0.9.3.9012 (12B.6A)\n\n- Bind environment probes to the source snapshot or an explicitly supplied expected version.\n- Align positive bootstrap examples and plotting tests with unchanged validity thresholds; retain negative tests.\n- Remove unreachable structured refit fallback; retain method-specific guard.\n- Consolidate current README and archive its predecessor. R runtime validation remains pending.\n\n'+t)
shutil.copy2(r/'README.md',a/'historical-README-12B5.md')
change('README.md',lambda t:'''# CCAflow\n\n**Current development snapshot 0.9.3.9012 (12B.6A). Release blocked.** No R installation, tests, build or check have run for this snapshot. See `LOCAL_VALIDATION.md`, `inst/environment/README.md`, `inst/documentation/RELEASE_STATUS.md`, and `audit/12B6A/REPORT.md`. The source-only documentation rendered for 12B.5 remains available at `inst/documentation/portal/index.html`; it is not runtime evidence. Historical validation reports are retained in `audit/12B5/` and `audit/12B6A/`.\n\n'''+t.split('# CCAflow\n\n',1)[1].split('## Validation status')[0]+'''## Validation status\n\nThe snapshot is not certified for release. Generic permutation calls require a scientifically justified declaration of null invariance before p-values can be reported. Pairs bootstrap assumes independent identically distributed units; use a compatible design plan for dependent observations. Exploratory bootstrap intervals and aligned coefficient summaries require at least 20 valid draws and 90% valid attempts by default; the thresholds do not establish coverage. Pilot percentile intervals missed null roots and performed poorly for some tied roots. Structured, partial and experimental refits remain restricted. Original-input coefficient interpretations require verified affine score reconstruction. Consult `cca_capabilities()` for conditional scientific scope; this registry is not runtime certification.\n\n## Methodological safeguards\n\n'''+t.split('## Methodological safeguards\n\n',1)[1].split('### Development safety update')[0].replace('use permutation/bootstrap or method-specific inference there.','use only scientifically authorized method-specific procedures; exploratory bootstrap does not establish inferential coverage.'))
# Replace install instructions referencing an unverified remote snapshot, retain link historical cheatsheet only as archived evidence.
change('README.md',lambda t:re.sub(r'## Installation\n.*?## Implemented families', '''## Installation\n\nInstall the exact local source snapshot in an isolated R library. From PowerShell after extracting the archive, use the preparation instructions in `inst/environment/README.md`. For example, after installing the required dependencies:\n\n```r\ninstall.packages("CCAflow_0.9.3.9012_source_12B6A.tar.gz", repos = NULL, type = "source")\n```\n\nUse the local source archive rather than assuming a remote GitHub branch matches this snapshot. For built vignettes, follow the 12C validation protocol; the source-only portal is available without executing R. The 12 consolidated quick references are in `inst/documentation/CCAflow_cheatsheets.pdf`.\n\n## Implemented families''',t,flags=re.S))
change('R/000-utils.R',lambda t:re.sub(r'  # Structured wrappers are resampled.*?\n  \}\n  fn <-', '  # Structured, partial and experimental fits were rejected by the guard above.\n  fn <-',t,count=1,flags=re.S))
# strict expected version from source, or explicit expected version if probe distributed standalone
(r/'inst/environment/probe_version.R').write_text('''# Internal environment-probe helper. No packages are loaded or installed here.
.cca_probe_expected_version <- function(script, expected = NULL) {
  root <- dirname(dirname(dirname(normalizePath(script, mustWork=TRUE))))
  desc <- file.path(root,"DESCRIPTION")
  source_version <- NULL
  if (file.exists(desc) && file.exists(file.path(root,"inst","environment","probe_environment.R"))) {
    d <- read.dcf(desc,fields=c("Package","Version"))
    if (nrow(d)!=1L || is.na(d[1,"Package"]) || d[1,"Package"]!="CCAflow" || is.na(d[1,"Version"]))
      stop("Invalid CCAflow source DESCRIPTION")
    source_version <- unname(d[1,"Version"])
  }
  if (!is.null(expected) && (length(expected)!=1L || is.na(expected) ||
      !grepl("^[0-9]+([.-][0-9]+)+$",expected))) stop("Invalid expected version")
  if (!is.null(expected) && !is.null(source_version) && !identical(expected,source_version))
    stop("Expected version disagrees with source DESCRIPTION")
  if (is.null(expected)) expected <- source_version
  if (is.null(expected)) stop("Supply --expected-version=VERSION when running outside the source tree")
  expected
}
.cca_probe_check_version <- function(installed, expected) {
  if (!identical(as.character(installed),expected))
    stop("Installed CCAflow version ",installed," differs from expected snapshot ",expected)
  invisible(TRUE)
}
''')
change('inst/environment/probe_environment.R',lambda t:t.replace('[--stan-compile] [--zoo-smoke]','[--expected-version=VERSION] [--stan-compile] [--zoo-smoke]').replace('if (!requireNamespace("CCAflow",quietly=TRUE)) stop("Install CCAflow first")\nstopifnot(as.character(utils::packageVersion("CCAflow"))=="0.9.3.9010")','''flags <- a[-c(1L,2L)]
if (any(!grepl("^--expected-version=",flags) & !flags %in% c("--stan-compile","--zoo-smoke"))) stop("Unknown probe option")
version_flags <- grep("^--expected-version=",flags,value=TRUE)
if (length(version_flags)>1L) stop("Supply only one expected version")
script_arg <- grep("^--file=",commandArgs(FALSE),value=TRUE)
if (length(script_arg)!=1L) stop("Run this script with Rscript")
script <- normalizePath(sub("^--file=","",script_arg),mustWork=TRUE)
source(file.path(dirname(script),"probe_version.R"),local=TRUE)
expected <- .cca_probe_expected_version(script,if(length(version_flags))sub("^--expected-version=","",version_flags) else NULL)
if (!requireNamespace("CCAflow",quietly=TRUE)) stop("Install CCAflow first")
installed <- as.character(utils::packageVersion("CCAflow"))
.cca_probe_check_version(installed,expected)
utils::write.csv(data.frame(expected=expected,installed=installed,library=find.package("CCAflow")),
                 file.path(dest,"snapshot_identity.csv"),row.names=FALSE)'''))
change('inst/environment/README.md',lambda t:t.replace('# Environment preparation (Windows 11) | 12B.4','# Environment preparation (Windows 11) | 12B.6A').replace('Repeat the installation and probe for selected profiles.','The probe reads the expected version from the extracted source DESCRIPTION and rejects a mismatched installed version. To run a copy of the probe outside the source tree, keep `probe_version.R` alongside it and pass `--expected-version=0.9.3.9012` explicitly. Version equality is not a file-integrity proof; verify the source manifest before installation. Archive `snapshot_identity.csv`.\n\nRepeat the installation and probe for selected profiles.'))
# change only legacy bootstrap/stability calls, respecting nested calls and preserving permutation B.
ledger=[]
for name in ['man/S3-methods.Rd','man/inference-validation.Rd','man/publication.Rd']:
 f=r/name;t=f.read_text(); edits=[]
 for m in re.finditer(r'\bcca_(?:bootstrap_grouped|bootstrap|stability)\s*\(',t):
  i=m.end();level=1;quote=None;esc=False
  while i<len(t) and level:
   c=t[i];i+=1
   if quote:
    if esc:esc=False
    elif c=='\\':esc=True
    elif c==quote:quote=None
   elif c in '\"\'':quote=c
   elif c=='(':level+=1
   elif c==')':level-=1
  body=t[m.start():i]; match=re.search(r'\bB\s*=\s*(15|19)\b',body)
  if match:
   edits.append((m.start()+match.start(1),m.start()+match.end(1),'99'))
   ledger.append((name,t.count('\n',0,m.start())+1,match.group(1),'99','Positive exploratory example; validity remains conditional'))
 for s,e,v in reversed(edits):t=t[:s]+v+t[e:]
 if name.endswith('inference-validation.Rd'):
  t=t.replace('exploratory summaries; B below 20 suppresses intervals','exploratory summaries; B = 99 demonstrates mechanics, not calibrated coverage')
  t=t.replace('print(boot_classic$correlation_ci)','print(boot_classic$correlation_ci)\n# Intentional suppression example: too few draws under the unchanged defaults.\nboot_short <- cca_bootstrap(cca_classic(d_agri$X, d_agri$Y), B = 19, seed = 1)\nstopifnot(!any(boot_short$correlation_ci$interval_available))',1)
 f.write_text(t)
# existing positive plots must not pass on empty/suppressed plots. Strong single root fixture for draw validity.
(r/'tests/testthat/helper-12b6a.R').write_text('''# Known separated leading population root; tests exercise reporting, not coverage.
cca_test_boot_fit <- function() {
  d <- cca_simulation_case("sparse",n=300L,p=3L,q=3L,rho=.95,seed=612L)
  cca_classic(d$X,d$Y,ncomp=2L)
}
cca_test_boot_expected <- function(fit,B=49L,seed=1L) {
  seen <- character()
  out <- withCallingHandlers(cca_bootstrap(fit,B=B,seed=seed),warning=function(w) {
    msg <- conditionMessage(w)
    if (grepl("Pairs bootstrap assumes|nominal coverage is not established",msg)) {
      seen <<- c(seen,msg); invokeRestart("muffleWarning")
    }
  })
  expect_true(any(grepl("Pairs bootstrap assumes",seen)))
  expect_true(any(grepl("nominal coverage is not established",seen)))
  out
}
cca_test_boot_plot_data <- function(p) {
  expect_s3_class(p,"ggplot")
  expect_true(is.data.frame(p$data) && nrow(p$data)>0L)
  expect_true(all(c("median","lower","upper") %in% names(p$data)))
  expect_true(all(is.finite(p$data$median) & is.finite(p$data$lower) & is.finite(p$data$upper)))
}
''')
change('tests/testthat/test-publication-weights.R',lambda t:t.replace('bt <- cca_bootstrap(fit, B = 15, seed = 2)','bt <- cca_test_boot_expected(cca_test_boot_fit(), B = 49L, seed = 2)\n  expect_true(bt$correlation_ci$interval_available[1])').replace('expect_s3_class(p_bt_both, "ggplot")','cca_test_boot_plot_data(p_bt_both)'))
change('tests/testthat/test-relatorio-correcoes.R',lambda t:t.replace('fit <- cca_classic(d$X, d$Y, ncomp = 2)\n  bt <- cca_bootstrap(fit, B = 19, seed = 1)','fit <- cca_test_boot_fit()\n  bt <- cca_test_boot_expected(fit, B = 49L, seed = 1)\n  expect_true(bt$correlation_ci$interval_available[1])').replace('fit <- cca_classic(d$X, d$Y, ncomp = 2)\n  skip_if_not_installed("ggplot2")\n  bt <- cca_bootstrap(fit, B = 19, seed = 1)','fit <- cca_test_boot_fit()\n  skip_if_not_installed("ggplot2")\n  bt <- cca_test_boot_expected(fit, B = 49L, seed = 1)\n  expect_true(bt$correlation_ci$interval_available[1])').replace('    expect_s3_class(p, "ggplot")\n    f <- tempfile(fileext = ".pdf")','    cca_test_boot_plot_data(p)\n    f <- tempfile(fileext = ".pdf")',1).replace('expect_s3_class(cca_plot(bt, quantity = "loading", block = "x", component = 1), "ggplot")','cca_test_boot_plot_data(cca_plot(bt, quantity = "loading", block = "x", component = 1))'))
# Tests directly exercise interval availability and warning without blanket suppression.
change('tests/testthat/test-nonlinear-resampling.R',lambda t:t.replace('b <- cca_bootstrap(f,B=25,seed=10)','b <- cca_test_boot_expected(f,B=25,seed=10)'))
change('tests/testthat/test-inference-06c.R',lambda t:t.replace('z<-cca_bootstrap_ci(b,min_valid=2);','expect_warning(z<-cca_bootstrap_ci(b,min_valid=2),"nominal coverage is not established");').replace('z<-cca_bootstrap_ci(b,min_valid=2,min_valid_fraction=.4);','expect_warning(z<-cca_bootstrap_ci(b,min_valid=2,min_valid_fraction=.4),"nominal coverage is not established");'))
(r/'tests/testthat/test-prevalidation-12b6a.R').write_text('''test_that("probe version identity rejects stale snapshots and conflicting declarations", {
  helper <- system.file("environment","probe_version.R",package="CCAflow")
  expect_true(nzchar(helper)); e <- new.env(); sys.source(helper,envir=e)
  root <- tempfile(); dir.create(file.path(root,"inst","environment"),recursive=TRUE)
  on.exit(unlink(root,recursive=TRUE),add=TRUE)
  probe <- file.path(root,"inst","environment","probe_environment.R"); file.create(probe)
  writeLines(c("Package: CCAflow","Version: 0.9.3.9012"),file.path(root,"DESCRIPTION"))
  expect_identical(e$.cca_probe_expected_version(probe),"0.9.3.9012")
  expect_true(e$.cca_probe_check_version("0.9.3.9012",e$.cca_probe_expected_version(probe)))
  expect_error(e$.cca_probe_check_version("0.9.3.9010",e$.cca_probe_expected_version(probe)),"differs")
  expect_error(e$.cca_probe_expected_version(probe,"0.9.3.9010"),"disagrees")
  unlink(file.path(root,"DESCRIPTION"))
  expect_error(e$.cca_probe_expected_version(probe),"Supply --expected-version")
  expect_identical(e$.cca_probe_expected_version(probe,"0.9.3.9012"),"0.9.3.9012")
})
test_that("positive and insufficient bootstrap draws are distinguished in plotted data", {
  skip_if_not_installed("ggplot2")
  f <- cca_test_boot_fit()
  short <- cca_test_boot_expected(f,B=19L)
  expect_false(any(short$correlation_ci$interval_available))
  expect_true(all(is.na(short$correlation_ci$lower)))
  expect_match(plot(short,quantity="weight")$labels$title,"suppressed")
  long <- cca_test_boot_expected(f,B=49L)
  expect_true(long$correlation_ci$interval_available[1])
  expect_gte(long$correlation_ci$valid[1],ceiling(.9*49))
  cca_test_boot_plot_data(plot(long,quantity="weight",block="both",component=1))
})
test_that("generic refit rejects structured methods before dispatch", {
  f <- cca_test_boot_fit()
  expect_s3_class(CCAflow:::.cca_refit_like(f,f$X,f$Y),"cca_fit")
  for (method in c("functional","dynamic","repeated","multiway","mixed")) {
    z <- f; z$method <- method
    expect_error(CCAflow:::.cca_refit_like(z,z$X,z$Y),"method-specific")
  }
  z <- f; z$partial <- list(marker=TRUE)
  expect_error(CCAflow:::.cca_refit_like(z,z$X,z$Y),"design-specific")
  z <- f; z$experimental <- list(marker=TRUE)
  expect_error(CCAflow:::.cca_refit_like(z,z$X,z$Y),"design-specific")
})
''')
# fix test validation CV mismatch: existing test uses agri data for validation and fitted model separate but tests plotting only; keep original data for CV.
change('LOCAL_VALIDATION.md',lambda t:t.replace('0.9.3.9011','0.9.3.9012').replace('Run `audit/12B5/validate_12B5.R`','Run `audit/12B6A/validate_12B6A.R`'))
change('cran-comments.md',lambda t:t.replace('0.9.3.9011','0.9.3.9012'))
change('inst/documentation/RELEASE_STATUS.md',lambda t:t.replace('0.9.3.9011','0.9.3.9012').replace('generic guard blocks legacy fallback; unreachable branch retained pending regression testing (F14).','generic guard remains; unreachable fallback removed in source (F14), regression pending.').replace('40 numbered HTMLs and combined PDF are source-only conversions','40 numbered HTMLs and combined PDF from 12B.5 are preserved source-only conversions')+'\n- Environment probe checks source DESCRIPTION or explicit expected version; positive bootstrap examples use sufficient attempted draws, without changing the minimum-valid policy. Tests remain unexecuted.\n')
change('inst/documentation/portal/index.html',lambda t:t.replace('Development snapshot 0.9.3.9011 |','Source-only documentation rendered for 0.9.3.9011 (12B.5); current snapshot 0.9.3.9012, runtime unvalidated |'))
import csv
with (a/'bootstrap_example_changes.csv').open('w',newline='') as f:
 w=csv.writer(f);w.writerow(['file','original_line','old_B','new_B','purpose']);w.writerows(ledger)
print('legacy example calls changed',len(ledger))
