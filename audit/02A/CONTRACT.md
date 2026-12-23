# S3 schema 1.0.0

Two additive public functions. Structural checks support cca_fit, cca_prepared and cca_multiblock; other result classes are not migrated. Migration preserves existing list fields, ordering, class and estimates and sets only ccaflow_schema_version. Legacy constructors are unchanged, so new and old fits remain untagged until explicit migration. No refit, capability decision or numerical repair. Coordinate space is derived from the current method, not from a cached tag. Kernel and latent weights have different interpretations. Unknown future versions fail closed. Multiblock engine output is checked only at the outer level.

Three testthat blocks cover migration, invalid structure and representation distinctions. Run in R locally; not executed here.
