# Verification report

The paper version is arXiv:2508.09910v2, 18 September 2025. Lean is 4.35.0 at `eb6cafb7290e8bd5f2937522d8d804f58f02bafc`, with Mathlib `56a005855ea17e0b0958f73ec801ae140b0a1679`. The package content is identified by [verification/source.json](verification/source.json), [verification/lean-sources.json](verification/lean-sources.json) and [verification/files.sha256](verification/files.sha256).

| Evidence | Completed check and scope | Outcome |
|---|---|---|
| Historical, 6 December 2026 | Ordinary project build, solution elaboration, exact statement probes, isolated proof-hole scan and transitive axiom queries on the original graph | Passed. All 23 queried solution targets depend only on `propext`, `Classical.choice`, `Quot.sound`. |
| Historical, 6 December 2026 | Actual comparator, asymptotics configuration, 12 declarations | Exit 0. Statement agreement, axiom checks and Lean default kernel acceptance. |
| Historical, 6 December 2026 | Actual comparator, Painlevé configuration, 11 declarations | Exit 0. Statement agreement, axiom checks and Lean default kernel acceptance. |
| Historical, 6 December 2026 | Actual comparator with Nanoda on Proposition 2.1 and Theorem 1.9 | Exit 0. Nanoda and Lean default kernel accepted the solutions. |
| Historical, 6 December 2026 | Ordinary `leanchecker` replay of `PaperComparator.Solution` | Exit 0. |
| Preparation, 9 December 2026 | Executable-token preservation for the main library, companions and comparator modules against their fixed source inputs | Passed for the mapped mathematical sources. Definitions, statements and proofs retain their executable tokens. |
| Preparation, 9 December 2026 | Source inventories, hashes, companion completeness, local dependency paths, public pins, documentation links, proof-hole isolation, content scan and shell syntax | Passed with `python3 -B verification/check.py` and `bash -n scripts/verify.sh scripts/verify-comparator.sh`. |

Historical evidence excerpts are in [verification/evidence](verification/evidence). [excerpts.json](verification/evidence/excerpts.json) records hashes of the original evidence files and the public copies, with an explanation of the excerpting. Launcher identifiers, source-history identifiers and machine locations were removed. The original checks used warmed pinned dependencies and isolated project artifacts. A scratch launcher initially failed because `/run/user` was absent. A private outer namespace supplied the mount point and the subsequent supported-sandbox runs passed. Preflight solution elaboration also initially failed on four explicit binder applications, which were supplied before the successful runs. These unsuccessful preliminary outcomes are distinct from the passing judgments.

The mathematical sources, target signatures and comparator JSON configurations retain their executable content from those historical checks. The package changes dependency locations to bundled source and moves the comparator files behind a Lake `srcDir` while preserving their module names. Historical checks therefore cover the original mathematical source and resolved revisions. A fresh clean build and execution of the adapted verification entry points on this packaged snapshot have not been performed. The new exact-type check file and scripts have received source and syntax checks only. The next build must establish Lake resolution and executable verification for the bundled layout.

The scope exclusions in [CORRESPONDENCE.md](CORRESPONDENCE.md) remain in force. Kernel acceptance establishes formal derivability of the displayed statements. Mathematical correspondence also requires the definitions, conventions and qualifications documented there and in [CORRECTIONS.md](CORRECTIONS.md).
