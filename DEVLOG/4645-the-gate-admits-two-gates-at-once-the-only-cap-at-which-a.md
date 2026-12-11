## Entry 4645 — 2026-12-10 18:18 PST — The gate admits two gates at once: the only cap at which a gate's test phase can meet its 6-minute limit

Fable tooling review change 4, third landing. A gate's test legs cost about 5,000 CPU seconds (5,242 measured at `38b4bd0b15`: Conformance host 2,681, Unit 1,814, RepoDrift 379, capture 368; `process_job` accounting), so on 32 processors N gates testing at once take at least N x 156 s: 312 s at 2 and 470 s at 3, against the 360 s limit. The gate cap (`gate_slot.DEFAULT_SLOTS`) is now 2, one constant, recorded as kb/Work PB7002 (a decision replacing the cap of 3 of kb/Work PB2514); the self-test arms read it, and DESIGN-test-build-ci.md section 3.14.6, MANDATORY-PRACTICES I1, the gate skill, the plan and the doc index state it. `gate_slot.py set-cap 3` raises it again if `flow_numbers.py` shows landings per day falling after a day of landings at 2.

Measured and not taken: `System.Diagnostics.Tracing.EventSource.IsSupported=false` in a run unit's runtimeconfig cuts a COBOL program's start from 77 to 57 ms of CPU and warm `ConformanceSuiteTests` from 1,245 to 1,063 CPU seconds (-15 %). It would switch managed counters off in every user's program, a product decision that a test-time change does not carry; the numbers are in kb/Work PB6988's addendum of this date, for a product decision note.

Not done, with numbers in the same addendum: Unit classes through the compiled-program store (at most 3 % of a gate), and the harness's 60 ms per judged program (needs `dotnet-trace collect -p`).

