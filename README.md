# Joint moments for the orthogonal and unitary symplectic groups

A Lean 4 formalisation of *Joint Moments of Characteristic Polynomials from the Orthogonal and Unitary Symplectic Groups*, arXiv:2508.09910v2 (18 September 2025). The main results concern USp(2N) and SO(2N) characteristic-polynomial joint moments, their Bessel hard-edge limits, finite-dimensional Laguerre moment formulas, and Painlevé V and III′ representations.

The library proves Theorem 1.3 for both groups, Proposition 1.4, Theorems 1.6 and 1.9, Corollaries 1.7, 1.8, 1.10 and 1.12, and Propositions 2.1, 2.5, 4.1 and 4.2 in the precise scope and conventions recorded in [CORRESPONDENCE.md](CORRESPONDENCE.md). The [corrections](CORRECTIONS.md) explain the hard-edge scaling, normalizations, parameter ranges and endpoint interpretations. Some supporting statements and applications remain outside the formalised scope.

Use Lean `4.35.0` and the committed Lake manifests. Companion mathematical sources are included under `vendor/`. Public dependencies retain exact Git revisions. The root entry point is `SymplecticOrthogonal.lean`.

```sh
lake build
python3 -B verification/check.py
bash scripts/verify.sh
bash scripts/verify-comparator.sh asymptotics
bash scripts/verify-comparator.sh painleve
bash scripts/verify-comparator.sh nanoda
```

The Python command performs source checks. The shell scripts run the Lean checks
and Comparator as described in [VERIFICATION.md](VERIFICATION.md).

A fresh Cloud checkout passed the ordinary build, the Solution build and all 23
exact-type/axiom checks on 10 December 2026. The project and required bundled
companion sources compiled freshly using pinned public dependency caches.
The [verification report](VERIFICATION_REPORT.md) records the completed build and
checks, separately from the preserved historical Comparator and independent-kernel
results.

The main library and bundled companion code are distributed under the Apache License 2.0. See [LICENSE](LICENSE), [DEPENDENCIES.md](DEPENDENCIES.md), [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) and [REFERENCES.md](REFERENCES.md).
