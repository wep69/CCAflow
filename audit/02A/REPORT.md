# 02A — S3 object contracts

Added cca_object_schema() and cca_upgrade_object(). Existing constructors and estimators remain byte-for-byte identical. Migration is explicit and attribute-only; no changes to score values, weights or class chains. The structural validator is not a scientific validity or capability gate. Unsupported classes and unknown schema versions are rejected. Three contrasting examples per API are supplied in the shared Rd page; three testthat blocks added, pending R execution. Legacy R files unchanged. Runtime checks and complete specialized-engine coverage pending.
