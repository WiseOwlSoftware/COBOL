## Entry 4210 — 2026-11-30 21:34 PST — PB6575: suite 85's second-compiler term reads 0

The status line read `second compiler 10`: nine GnuCOBOL failures with cause `unclassified` and one test with no GnuCOBOL
verdict. Re-probed on GnuCOBOL 3.2.0 at `-std=cobol85`: the eight runaways and g85_f29_05 all carry a USE BEFORE REPORTING
declarative that GnuCOBOL's report writer re-invokes without end (g85_f01_06 with the declaratives deleted terminates), so
each is a `gnucobol-nonconformance` of `§1985:XIII.4.9.4 GR1` (eight) or `§1985:XIII.4.3.4 GR5` (g85_f29_05), both checked
with `cite.py`. pb6497-switch-condition-item-qualified-85 is `portable: unverified`, so it sits in no suite manifest and the
earlier recording never ran it; a one-test manifest under WSL gave PASS, recorded by `measurements.py record`.
`suite_status.py --edition 85`: second compiler 10 before, 0 after. No compiled program changed. Self-review: only
`conformance-suite/measurements/gnucobol.json` and kb/Work notes changed; no code, so no sibling arm exists beyond the nine
named (the status line counts zero unclassified).

