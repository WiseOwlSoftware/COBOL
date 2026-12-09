## Entry 4560 — 2026-12-09 01:24 PST — PB4696: the NIST-85 crosswalk carries NIST's Nucleus numbering to the held text's; S10 (PB4689) waits on Stage 4

Wave 20262409 group A held ten conformance-suite slices (PB4683, PB4685-PB4687, PB4689-PB4692, PB4696, PB4697). Eight wait
on another in the chain; PB4689 (S10) and PB4696 (S17, Stage 4) were the two the register showed unblocked.

**S10 settled against its design, not started.** Design section 8 plans "the slices only they need (S5, S10-S13, S20)"
after the 85 suite, and section 12.1 takes them "off the 85 path" because a 1985 row's test runs at 85 alone. PB4689 carried
only PB4688 as a blocker, so it was routed in three waves and never started. It now waits on PB4696, as S5 (PB4683) does,
and design section 13 says so (addendum `kb/Work/PB4689/2026-12-09-s10-waits-on-stage-4.md`).

**The renumbering table (PB4696).** The re-probe at main 31e24061f4: `crosswalk.py` read `6341 of 6931 ISO-language units
owed (... mapped 1093, ambiguous 3399, unmapped 2432 ...)`. CCVS85 numbers chapter VI's Nucleus statements without ENTER,
which the held text prints as VI.6.12 (§1985:VI.6.12.1 p1), so NIST's 6.n from 6.12 is the held 6.(n+1). Measured before
building it: from 6.12, 696 units' words name the held 6.(n+1) and none the held 6.n (four INSPECT units match INITIALIZE
through INITIAL); below 6.12, 194 units name the section they cite; no other chapter shifts. `crosswalk.RENUMBERED` holds the
table, `crosswalk.held` applies it to each cite before `resolve` reads the section, and the words-agree check still decides.
`--build` kept all 743 adjudicated entries verbatim with 0 conflicts and changed 36 files (35 NC, 1 OB): 511 units moved from
`open` to `rows`, 665 stay `ambiguous` with the held section as `literal`, and no mechanical `rows` entry changed. Mapped
went from 1,093 to 1,604, and `suite_status.py --edition 85` reads `NIST 5852` (was 6341). Design section 6.3 states the
table and the second step. PB4696's `editions` is now `[1985]`: the crosswalk is the 85 suite's NIST term.

**Tests.** The crosswalk self-test's case 06 is replaced: `held` is tested directly (6.12 to 6.13 with its rules and page,
below 6.12 unchanged, a whole section, a slash pair, another chapter, a page alone), and NIST's MULTIPLY 6.19.4 now maps to
the held MULTIPLY. A new case 06b keeps the `by-name` arm under a held section the words do not name. Case 05's
format-keyed example uses NIST's own number. `crosswalk.py --check`: GREEN.

**Self-review.** The table is a fact about NIST's references, the map's job, so it lives in the mechanical map and not in
per-unit adjudications. `parse_reference` stays a pure reader of NIST's tokens. No second copy of the shift remains:
`by_name`'s docstring no longer describes it.

