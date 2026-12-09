**2026-11-22, the closing arm landed (wave 20262141, group B): the 15 argument-rule rows and the written ROUNDED phrase at the transfer.**

**The written ROUNDED phrase (the open item of the run-time addendum).** Re-probe on 758f03004b, `--std 2014`, ARITHMETIC IS STANDARD,
`COMPUTE R ROUNDED MODE IS TRUNCATION = 1 / K * K` into PIC V9(5) (K = 3): stored `.00000` with the size error condition, because
`NumericRenderer.SidiAtTransfer` read "no ROUNDED phrase" off the receiver's mode, and ROUNDED MODE IS TRUNCATION has the mode of no
phrase; the 32 nines were rounded to 31 digits (1.000...) before the truncation. §2014:8.8.1.3.1.3.4 situation 3 rounds only a resultant
"for which the ROUNDED phrase has not been specified" (`cite.py --check` OK). Fix: the bound `Receiver` and `BoundCorresponding` carry
`Rounded` (the phrase is written), `ReceiverContext.Of` takes it, and `SidiAtTransfer` asks it. After: `.99999`, no size error; a bare
ROUNDED under DEFAULT ROUNDED MODE IS TRUNCATION the same; ADD CORRESPONDING ... ROUNDED MODE IS TRUNCATION truncates the 32-digit sum.
Witness `conformance:cases/14.7.4-ROUNDED/pb5575_standard_rounded_truncation_is_a_phrase` (2014).

**The argument rows.** Each row's rule is tested against the 32-digit value of an argument expression the earlier arms already formed;
none had a witness. `conformance:cases/15.2@2002-ARGUMENTS/pb5575-std-arith-argument-rules` (2002, checking on, a declarative reporting
EC-ARGUMENT-FUNCTION) builds each leg so that the exact value and the 32-digit value fall on opposite sides of the rule (B * 100 + 9 -
B * 100 is 0, exactly 9; (1 / K * K - 1) * 10 ** 30 is -0.01, exactly 0). All 15 rows recorded CONFORMS by batch
`pb5575-std-arith-argument-rules-2002` (GAP 1165 to 1150): 2002-AR-15.2-5, -15.2-9, -15.8.2-2, -15.37.2-1, -15.43.2-2, -15.52.2-2,
-15.69.2-5, -15.81.2-1, -2, -4, -6, 2002-RV-15.35.3-1, -15.47.3-2, -15.51.3-2, -15.81.3-2.

**The doc lead (R2-1).** `docs/NUMERIC_DESIGN.md`'s ARITHMETIC IS STANDARD paragraph already names `PowStandard`/`MulStep` and
PROHIBITED's unchanged value; this landing adds the written-phrase rule there.

**Sibling registered, not fixed (report lead).** `ReportWriterEmitter.TransferImage` reads a SUM clause's ROUNDED phrase off its mode
(`sum.Rounding != CobolRounding.Truncation`), so `SUM ... ROUNDED MODE IS TRUNCATION` is delivered as a MOVE, not as the COMPUTE with the
ROUNDED phrase §2023:13.18.54.4 GR4 names.
