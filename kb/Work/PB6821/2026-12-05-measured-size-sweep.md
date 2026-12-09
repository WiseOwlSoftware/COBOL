**2026-12-05, the size sweep PB6821 asked for, and what it decided (a measurement; source `E:\COBOL-coord\scratch\perf-analysis\back-end.md` F9, F10, F11).**

Instrument: a scratch host over the built `WiseOwl.Cobol.Compiler.dll` (Release, outside every git tree) that runs `CompilerDriver.Compile` at `--std 85 --nist` in one process, once as CheckOnly and once in full, eight repetitions; the table is the full compile's wall time at repetitions 5-8 (warm JIT), other host load present, so the times are the order of magnitude and the line counts are exact.

| NIST program | COBOL lines | emitted C# lines | full compile, warm | per emitted line |
|---|---|---|---|---|
| SQ146A | 510 | 1,486 | 0.30 to 0.46 s | 0.2 to 0.3 ms |
| NC211A | 1,896 | 5,635 | 0.92 to 1.47 s | 0.16 to 0.26 ms |
| IX113A | 5,816 | 18,072 | 1.4 to 2.1 s | 0.08 to 0.12 ms |

**F9 (one `__Dispatch` method): NOT adopted, by measurement.** Three programs from 0.5k to 5.8k lines show cost per emitted line falling, not rising: no superlinear pass in the one method (IX113A holds 538 `case` labels). Per-paragraph methods would change PERFORM, GO TO and fall-through plumbing for no measured gain; CONTROL_FLOW_DESIGN D1 now records the measurement. A program past 18k emitted lines was not measured.

**F10 (1985 arithmetic): fixed.** Emitted lines are what costs, and the shape was 13 lines per unphrased statement: IX113A held 137 unread `bool __sizeErrN` flags, 549 catch lines and the nested outer try. The unphrased COBOL-85 statement now writes no flag and writes the outer try only when a line is written outside a receiver's own try (`CodeWriter.DeferBlock`). IX113A 18,072 to 17,024 lines (minus 5.8 percent), 916,166 to 863,398 bytes; NC211A 5,635 to 5,518 lines. The wall-time change is inside the host's noise at these sizes, so no time saving is claimed.

**F11 (duplicate `NumProfile` fields): not done, and not worth a mechanism.** NC211A declares 95 profiles of 30 distinct initializers, IX113A 242 of 9: 65 and 233 one-line static fields, about 1 percent of the emitted lines. `DataItem.ProfileName` is `_P_<Uid>` and is read from more than 30 emitter sites (and qualified by owner class across classes), so interning it is a rename through every one for a saving no measurement can see.
