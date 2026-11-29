## 2026-11-28 - the intrinsic binder's last literals, the OO expansion rules, the locale-name family (wave 20262186 group C)

**What landed.** Each site below now names the rule of the edition in force, and every locator went through `cite.py --check`. For a
syntax diagram that cite.py cannot quote, the Format heading was read.
- `IntrinsicBinder.cs`: the function-pointer parentheses rule (COBOL2234, §2014:8.4.2.2.2 SR5; it is a 2014 construct) and OMITTED
  as an intrinsic argument (COBOL1544: §2002:8.4.2.2.2 SR5, §2014:8.4.2.2.2 SR7). Also the REPOSITORY hint of COBOL1501
  (§2002:12.2.7.3 GR12, §2014:12.3.7.3 GR12), the bracket rule of the NUMVAL-C/NUMVAL-F LOCALE alternatives (§2002:5.1.5.1,
  §2014:5.2.5.1) and the report SUM rule (now `CiteRuleFrom2014`).
- `RefModBinder.LiteralRefModRangeViolation` (COBOL2670): §2002:8.4.2.3.3 and §2014:8.4.2.3.3 GR5b/GR5c. The 2023 locator was the
  non-designator `5) b)` and is now GR5b. This landed with kb/Work PB6351.
- `OoExpansion.Expand` (COBOL2240 and its ExpandsPhraseInvalid siblings): SR4/SR7, GR5/GR8, 9.3.12/9.3.13 and the uniqueness rule
  (§2002:8.4.5.3 / §2002:8.3.1.1.1); COBOL0813's USAGE clause (§2002:13.16.58.3 GR14, §2014:13.18.60.3 GR21); COBOL1761
  (§2002:12.2.7.2 SR1).
- The locale-name family COBOL1664/1666/1667/1668: PICTURE LOCALE (§2002:13.16.38.2 SR31, §2014:13.18.40.2 SR34), SET LOCALE
  (§2002:14.8.35.2 SR24-SR27 and Format 10, the 2014 rules one higher), ALPHABET IS LOCALE (§2002:12.2.6.2 SR21) and CHARACTER
  CLASSIFICATION (§2002:12.2.5.2 SR3).

**Measured** with `WISEOWL_COBOL_RECORD_CITATION_SWEEP` over the refusal theory, on the merged base (main c66aa7b23a plus
worktree-wf_b4c2565d-c5e-1):
- 2002: 485 codes before, 475 after; 2976 lines recorded (the 2026-11-27 addendum measured 3008).
- 2014: 498 codes before, 487 after; 2746 lines recorded (2774 on 2026-11-27).

The ratchet `edition-citation-sweep.json` dropped COBOL1544, 1630, 1664, 1666, 1667, 1668, 1925, 2049, 2240 and 2670 at both
editions, and COBOL2234 at 2014. COBOL1630 and COBOL2049 had already stopped offending on main, so the ratchet was stale there.

**Left in `IntrinsicBinder.cs`.**
- COBOL1660 (the HIGHEST/LOWEST/SMALLEST-ALGEBRAIC float-argument arm) cites §2014:8.8.4.1.3.3 GR3l at 2002. 2002 has no IN-ARITHMETIC-RANGE
  condition and its HIGHEST/LOWEST-ALGEBRAIC text has no range rule (§2002:15.33.2 AR1), so whether the refusal applies at 2002 at
  all is an edition-behaviour question. It is registered as a lead in the wave report, not re-cited.
- The run-time texts of `CobolIntrinsics.*` (the run time has no edition).

The sweep outside this file stays as the 2026-11-27 addendum lists it.
