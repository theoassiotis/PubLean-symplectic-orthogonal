# Verification commands

The pinned toolchain is Lean 4.35.0. The package uses exact public dependency revisions and bundled companion sources. `verification/source.json` records the paper version and dependency graph, `lean-sources.json` records source hashes and executable-token hashes, and `statements.json` records the complete main-result signatures. `files.sha256` inventories the package payload, excluding itself.

```sh
python3 -B verification/check.py
bash scripts/verify.sh
bash scripts/verify-comparator.sh asymptotics
bash scripts/verify-comparator.sh painleve
bash scripts/verify-comparator.sh nanoda
```

The Python command checks file and Lean token inventories, all 23 signature contracts, production proof-hole absence, the designated challenge placeholders, local dependency paths, public pins, bundled module imports, documentation links and prohibited-content patterns. These are source checks. `scripts/verify.sh` also runs the ordinary project build, solution elaboration and `verification/Check.lean`, which consumes all 23 complete types and prints their transitive axioms. The allowed axioms are `propext`, `Classical.choice` and `Quot.sound`.

The comparator commands require Linux, Bubblewrap and permitted user namespaces. Each invokes the pinned toolchain's actual `lake comparator` and its supported sandbox. The outer namespace supplies the `/run/user` mount point needed on some Linux hosts. The `asymptotics` configuration covers 12 declarations and `painleve` covers 11. The `nanoda` configuration checks Proposition 2.1 and Theorem 1.9 with the independent Nanoda implementation in addition to Lean's default kernel. A successful comparator command must exit 0 and report `Your solution is okay!`. The timeout defaults to 2700 seconds per configuration.

Lake's `PaperComparator` library uses `srcDir = "comparators"`, preserving module names `PaperComparator.Challenge` and `PaperComparator.Solution`. The challenge imports `SymplecticOrthogonal.Applications` and its eight-module project closure for the actual definitions and supporting lemmas. Solution imports the original proofs. The challenge surface includes the ensemble laws, probability Haar integrals, singular endpoint predicates and coefficient types. The target propositions themselves are explicit. Intentional `sorry` occurs only in Challenge. The default project build excludes the challenge library.

Logs from script execution are placed in a fresh directory under `.lake/verification`. Use a separate checkout and build directory, with `LEAN_NUM_THREADS` suited to available resources. The complete package has no dependency on a private source checkout. [VERIFICATION_REPORT.md](VERIFICATION_REPORT.md) records the actual completed checks and the boundaries of the historical evidence.
