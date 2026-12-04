## Entry 4337 — 2026-12-03 13:41 PST — PB5900: at 2002 and 2014 a line-framed WRITE or REWRITE refusal is reported as '99', not '71'

**Mechanism.** The connectors keep each I-O condition in the runtime's one vocabulary, which is COBOL-2023's. PB5882 projected that vocabulary onto the 1985 lists at `--std 85`. From 2002 on, `FileConnector.ProgramStatus` passed the condition through unchanged, so a 2002 or 2014 program could be told the four values that only 2023 lists: '06', '09', '62' and '71'. `§2002:9.1.12` (and `§2014:9.1.12`, which lists the same values) has no 7x class. A condition the implementor adds is a 9x: "This condition shall not duplicate any condition specified by the I-O status values 00 through 61" (`§2002:9.1.12.9 item 1`).

**Re-probe.** I ran `pb5882_io_status_1985_values` at `--std 2002` and `--std 2014` on d1671c8628. Both printed `USE 71` and `W1 71`. The READ's '09' and '06' were already gone before 2023, because PB5903's `LineSequentialFileRules` gives '00' and '04' there. With `>>TURN EC-I-O CHECKING ON` at 2002, the failed WRITE also raised EC-I-O-RECORD-CONTENT, an exception name 2002 does not define.

**Fix.** I added a second projection, `IoStatus2002`, read by `FileConnector.ProgramStatus` through the new `DialectBehavior.IoStatusValuesOutside2002List` (from 2023; VCR row 7.137). `IoStatus2002.AddedIn2023` names the four values, and each is reported through `IoStatus1985.OwnValues`, the one table of this implementation's 9x. That gives '71' as '99', '62' as '98', '06' as '04' and '09' as '00', so each condition has one documented value at every edition before 2023. '99' now raises EC-I-O-IMP. The window covers 2014 because 2014's list is 2002's. No 2014 catalog, inventory or witness work was spent, in line with the owner's 2014 hold (kb/Work/PB5900/2026-12-03-landing.md).

**Tests and docs.**
- New golden `conformance-suite/wiseowl/cases/14.8.47@2002-WRITE-STATEMENT/pb5900_io_status_2002_values` (accept 2002): WRITE and REWRITE refusals give 99, the USE procedure runs, and the file is unchanged.
- New `IoStatus2002Tests`: re-reads the 2002 and 2014 lists from the transcriptions, checks that every `FileStatusCode` is covered, and checks that class and criticality are kept.
- Docs updated: FILES_DESIGN D33, the conformance statement's section 3.13, DOC-A.1-150, VCR rows 7.86 and 7.137, and `compiler-facts.json` (regenerated).
- Rows: none; `§2002:9.1.12` is outside the 2002 catalog's denominator.

**Self-review.**
- One mechanism: `ProgramStatus` is the one projection site, and the 9x table is not copied.
- The added cost is one array read per status read.
- The diff has no C# text in a bound node.

