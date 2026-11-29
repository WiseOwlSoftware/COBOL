## Entry 4116 — 2026-11-28 17:27 PST — kb/Work: PB6401 — the implementer's cheap audits omit build-local's fail-fast audits

Files PB6401. Train 20261129T011212Z went RED at its first gate run on "RETIRED NAMES RED — fail-fast ... NO TEST RAN" (`kb/Work/PB2683.md:64`
spelled a pre-rename project path), and a sibling sweep found the same in `kb/Work/PB2351.md:47`. The implementer's cheap-audit list
(`cobol-implementer.md` step 8) lacks build-local's fail-fast audits, so one member's slip costs a whole train rebuild. The note records the
evidence and a fix shape: one list owned by build-local, run by the implementer, pinned by a drift test. No code changes.

