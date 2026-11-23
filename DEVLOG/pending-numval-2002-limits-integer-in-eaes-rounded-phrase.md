## The NUMVAL family's 2002 limits, INTEGER inside the 2014 equivalent expressions, and the written ROUNDED phrase under ARITHMETIC IS STANDARD

Wave 20262141, group B (compile-time and standard arithmetic). Five of the group's seven notes land here; PB5648 (native arithmetic
in effect for binary and float operands under ARITHMETIC IS STANDARD) and PB6042 (a NaN argument's EC-DATA-NOT-FINITE at its
reference) are each their own mechanism and go to a fresh agent.

**PB5718.** At `--std 2002` and `--std 2014` under ARITHMETIC IS STANDARD, TEST-NUMVAL, TEST-NUMVAL-C and TEST-NUMVAL-F of a
32-digit argument printed 0 and NUMVAL returned the value. `ArithmeticModes.NumvalDigitCap(Standard)` was 34, STANDARD-DECIMAL's,
on the reasoning that the mode runs on the same decimal carrier. The text says otherwise in both editions that have the mode:
§2002:15.54.2 AR1 "digit is a string of one to 31 digits" for every mode, and §2014:15.86.3 RV1 NOTE 2 "If either standard
arithmetic or native arithmetic is in effect, because the character in error for an argument that is greater than 31 digits is
the 32nd digit". The row is now 31; the TEST- functions report the 32nd digit and NUMVAL raises EC-ARGUMENT-FUNCTION. The golden
`pb256_test_numval_mode_flags`, which pinned the 34, was re-derived.

**PB5719.** `NvfScan` took four exponent digits at every edition; 2002 has three (§2002:15.56.2 AR1, §2002:15.77.3 RV1 NOTE 2),
so TEST-NUMVAL-F ("1.5E+1234") is 9 there. The sibling on the way: TEST-NUMVAL-F's magnitude leg was keyed on `digitCap == 34`,
so 2014 ARITHMETIC IS STANDARD measured a magnitude against the standard-decimal item's 10^6145 where §2014:15.88.3 RV1 NOTE 6
names the standard intermediate data item's capacity, 10^1000 − 10^968 (§2014:8.8.1.3.1.1): "15E+999" printed 0, not 5. The scan
now takes the exponent width (`DialectBehavior.NumvalFExponentRules`, VCR row 7.117) and the capacity
(`ArithmeticModes.NumvalFCapacityExponent`: none native or at 2002, 999 standard from 2014, 6144 standard-decimal) as parameters.

**PB6069.** At 2014 the equivalent expressions of MOD (§2014:15.60.3 RV1) and INTEGER-PART (§2014:15.45.3 RV1, which REM and
FRACTION-PART name) contain FUNCTION INTEGER, whose standard intermediate argument §2014:8.8.1.3.1.3.1 situation 2 rounds to 31
digits (VCR row 7.81). The bodies floored the unrounded quotient: MOD (-(10^32 − 3), 3) was -1 where the expression gives -7, and
INTEGER-PART (1 / 3 * 3) 0 where it gives 1. `DecArithmetic` now carries the INTEGER argument rounding and spells INTEGER and
INTEGER-PART (`Integer`, `IntegerPart`); the earlier 2014 golden that pinned INTEGER-PART 0 read only the outer argument and was
re-derived. The note's FACTORIAL arm did not reproduce: on the base build it raises EC-ARGUMENT-FUNCTION with checking on.

**PB5655.** Adjudicated, no code change: the 2014 compile-time arithmetic runs "as if" standard-decimal, whose normative default
is NEAREST-AWAY-FROM-ZERO (§2014:11.9.9.2 GR4a); the informative §2014:D.16.1 says TRUNCATION "is also the default for
standard-binary and standard-decimal arithmetic", which contradicts both rules it summarizes. The determination is in
DOC-A.1-29 and the 2014 citation in `CompileTimeArithmetic.StandardDecimal`.

**PB5575 (closed).** `SidiAtTransfer` read "no ROUNDED phrase" off the receiver's mode, so `ROUNDED MODE IS TRUNCATION` took the
31-digit rounding §2014:8.8.1.3.1.3.4 situation 3 gives only a resultant "for which the ROUNDED phrase has not been specified":
`COMPUTE R ROUNDED MODE IS TRUNCATION = 1 / 3 * 3` into V9(5) stored .00000 with a size error. `Receiver` and `BoundCorresponding`
now carry `Rounded`, and `ReceiverContext.Of` takes it. The note's 15 argument rows each got a leg in
`15.2@2002-ARGUMENTS/pb5575-std-arith-argument-rules`, built so that the exact and the 32-digit value fall on opposite sides of the
rule (B * 100 + 9 − B * 100 is 0, exactly 9).

**Rows.** 23 rows of the 2002 inventory recorded CONFORMS (batches `pb5718-pb5719-numval-2002`, GAP 1173 to 1165, and
`pb5575-std-arith-argument-rules-2002`, 1165 to 1150).

**Self-review** (architecture, code, performance, duplication): the edition and mode facts each have one table
(`ArithmeticModes`, `DialectBehaviors`) and the emitter only names them; no allocation was added to a hot path. Found and
registered rather than fixed: `ReportWriterEmitter.TransferImage` reads a SUM clause's ROUNDED phrase off its mode, the same
mode-as-phrase mistake in the report writer.
