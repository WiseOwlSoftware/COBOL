# PB6745: the four stale-read leads of the 1985 refuters, all real defects (2026-12-11)

The refuters of `E:/COBOL-coord/scratch/finish-1985-reads/out/1985-stale-1-refute.json` and `1985-stale-2-refute.json` found four rows whose CONFORMS verdict
stood on a wrong answer or a missing refusal. Each was re-probed on this branch's build, the 1985 text derived (every citation checked with cite.py), fixed at its root with
goldens, and the row's record restated with the new witnesses.

| Row | Note | Outcome |
|---|---|---|
| 1985-GR-IV.4.2.2.2.3-L2.3 | PB7005 | Defect. `EVALUATE ALL "AB" WHEN "ABAB"` and `IF "ABAB" = ALL "AB"` took the other literal's length at 85. A literal is no data item (GRL2.1, GRL2.3); from 2002 it is an association (§2002:8.3.1.2.5.3 GR2b). `DialectBehavior.FigurativeAssociatesWithLiteral`. |
| 1985-GR-X.5.1-4 | PB7006 | Defect, every edition. Every statement naming a file implicitly references its FILE STATUS, RELATIVE KEY, ASSIGN USING, DEPENDING ON and LINAGE items; a USE FOR DEBUGGING identifier is an explicit reference. COBOL2746. |
| 1985-GR-VII.1.3.5-5 | PB7007 | Defect. The LINAGE violation latch had no 1985 text; at 85 a WRITE ADVANCING PAGE re-reads the values (§1985:VII.3.7.4 GR7b). `DialectBehavior.LinageViolationLatchesUntilClose`. |
| 1985-GR-XIII.3.10.7-1 | PB7008 | Defect. The page heading's upper limit ignored the report heading that 85 always places before it on page 1, while the report footing twin enforced its limit. The golden `pb5981_report_heading_lower_limit_first_detail_85` had a page heading at LINE 3 under a report heading ending at line 4; its page heading moved to LINE 5. |

The posture the refuter weighed in PB7008 (a report heading that is SUPPRESSed makes the arrangement legal) is kept as it is for the report footing under a page footing: 1985 has no PRESENT WHEN, the description fixes both groups, and the screen takes the widest region (`docs/conformance/4/REPORT-LAYOUT-SCREENS.md`).
