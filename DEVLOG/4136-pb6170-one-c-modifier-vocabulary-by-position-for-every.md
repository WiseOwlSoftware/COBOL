## Entry 4136 — 2026-11-29 09:51 PST — PB6170: one C# modifier vocabulary, by position, for every repository tool that reads C# by pattern

**The mechanism.** Six tools read C# declarations by regular expression or token set, and each wrote the words that may
open a declaration by hand: ten copies (`code_location.MODIFIERS`/`LOCAL_MODIFIERS`, `drift_rules.TYPE_DECL`/`CLASS`/`_TYPE`
and `test_types`' abstract flag, `source_units._MODIFIERS`, `prune_worktrees.DECL`/`METH`, `buildgraph.FIRST_TYPE`/`TYPE_DECL`,
`gen-vault-reference.ps1`'s `$declRx`). PB6168's C# 15 `closed` broke the resolver's copy, which made
SpecTraceabilityInventoryDriftTests red, and every other copy then had to learn the word by hand.

**Re-probe.** On this tree the copies were all still there: the new net, run before the conversion, named eleven lines
in the six tools. The `closed` symptom itself had already been fixed by hand in PB6168.

**The fix.** `scripts/csharp_modifiers.json` states the words once, by the POSITION they may stand in (`type`, `member`,
`local_function`, `abstract`). `scripts/csharp_modifiers.py` reads it for Python (`TYPE`, `MEMBER`, `DECLARATION` = type |
member, `LOCAL_FUNCTION`, `ABSTRACT`, `alternation`), and `gen-vault-reference.ps1` reads the JSON. Every site now builds
its pattern from a position. A reader that needs less than a position subtracts from it and says why:
`prune_worktrees.METH` drops `new`, which also opens an object creation, and `drift_rules._TYPE` drops `private` and
`protected`, because no test can name a nested type that is private or protected. The code-location twin's set equals
`DECLARATION` exactly, so its parity with the C# resolver is unchanged. The JSON is a build input (the Cli project's
opt-in Exec step) in `build_targets.json`, and both new files are CODE_READS in `lane_classification.py`. The INERT LANE
audit found the second omission before the fix.

**Behaviour neutrality.** I ran each old pattern against its new one over all 2443 tracked `.cs` files. No match was
lost. The only gains are `ref struct` declarations that the old type lists missed (buildgraph 2, both in `src/`, which
its audit does not read; the branch survey 12). A first cut that used whole positions gained 519 private nested types in
`_TYPE` and 73 `new` expressions in `METH`. That differential produced the two subtractions above.

**Tests.** `scripts/selftests/csharp_modifiers/test_vocabulary.py` has six cases: the positions agree, a repeated word
is refused, the alternation reads each word whole, the net finds a planted list, the audit runs on a planted tree, and
the real tree holds no copy. `gen-vault-reference.ps1 -Check` generates 2545 type notes (documentation debt 68) both
before and after the change.

**Self-review.** One mechanism (vocabulary) apart from the lexer (`csharp_lexer.py`), the subtractions documented at each
reader, no hot path. `orient.py`'s `_MODS` is in the public skill submodule, so it stays upstream's (a lead).

Verdict lines: `=== SELF-TESTS: GREEN — 11 ran in 32s ...`; RepoDrift filtered `Passed! - Failed: 0, Passed: 37` and
`Passed: 12`; `=== BUILD TARGETS: GREEN ...`; `=== INERT LANE CHECK: GREEN ...`; semgrep verify `PASS`; `work.py check`
`5446 work items, all well-formed`.

**Train red, fixed (wave 20262199 A).** Train 20261129T072145Z's gate failed fast on LINE ENDINGS: the case file's
planted-JSON write (`test_vocabulary.py:26`, `write_text(..., encoding="utf-8")`) did not state `newline=`, so on Windows
it writes CRLF (kb/Work PB3029). It now states `newline="\n"`. The first branch never ran that audit, because the gate
stopped every other audit at the first red (PB3061). So this re-run took the whole `gate_audits.AUDITS` list, 35 audits,
on the cherry-picked tree. All 35 are GREEN, including `=== LINE ENDINGS: CLEAN — 55941 tracked text files ...` and
`=== SELF-TESTS: GREEN — 239 ran in 176s`. FLEET PRACTICES was GREEN once the worktree's `tools/claude-skills`
submodule was checked out. RepoDrift filtered: `Passed! - Failed: 0, Passed: 49`.

