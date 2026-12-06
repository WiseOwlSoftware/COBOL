## Entry 4430 — 2026-12-05 13:02 PST — Compiler performance: PB6807, PB6808 and sixteen findings PB6810-PB6825 filed

The owner made compiler performance the top priority on 2026-12-05 after a gate held about 200 `cobol.exe` on 32
processors and a 40-line program measured about 4 s of CPU per cold compile. PB6807 files the runner-drift family's
oversubscription (32 partitions, each `run.py --jobs 8`); PB6808 the per-compile cold cost. Four read-only source
analyses (front end, binder, back end, start-up and harnesses; no builds, so every cost is an unmeasured estimate)
found sixteen more mechanisms, filed as PB6810-PB6825 under cluster PB6808. PB6810, per-phase timing, comes first:
the compiler has none, and every other note's measurement needs it.

