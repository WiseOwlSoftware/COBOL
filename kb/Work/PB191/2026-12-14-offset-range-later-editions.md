## PB191 addendum: the offset range in every edition, and a rule the decision did not weigh

**The range is the same in every edition.** CURRENT-DATE and WHEN-COMPILED return offset hours "in the range 00 through
12" behind and "in the range 00 through 13" ahead in §1989:A.2.11.3 RV1, §2002:15.16.2 RV1, §2014:15.18.2 RV1 and
§2023:15.21.3 RV1 (WHEN-COMPILED: §2002:15.80.2, §2014:15.92.2, §2023:15.99.3, each carrying the same table). The
2023 annex (§2023:D.31.3.2, informative) gives no range. The determination departs beyond +13 hours (+14:00, the Line
Islands) and beyond −12 hours (−13:00 and −14:00, reachable only through the `WISEOWL_COBOL_CLOCK` pin, which parses a
`DateTimeOffset`; no host zone is below −12:00). docs/conformance/3/D-UTC-OFFSET.md states this correctly; the
design's IF107A sentence said "+14:00 and -14:00" and is corrected (DESIGN-conformance-suite.md §6.3).

**Not weighed in the decision: the offset time formats.** Since 2014 the standard's own offset time formats, used by
FORMATTED-CURRENT-DATE, FORMATTED-TIME and FORMATTED-DATETIME, admit offset hours 00 through 23: "The offset-hours subfield of the
data associated with a basic or extended offset time format shall contain a value from 00 to 23 inclusive"
(§2014:15.3.1.2.5; §2023:15.3.3.6.2). So in 2014 and 2023 a +14:00 offset is a permitted value of FORMATTED-CURRENT-DATE
and outside the range of CURRENT-DATE: the standard's newer facility supports the true-offset reading, and CURRENT-DATE's
table is carried unchanged from 1989, before the Line Islands moved to UTC+14:00 in 1995.

**The 2027 draft keeps both rules.** ISO/IEC CD 1.3 1989:202x (2026-05-13, E:/COBOL-coord/specs-drafts) prints the same
CURRENT-DATE table (printed page 883: "two numeric digits are returned in the range 00 through 12" behind, "in the range
00 through 13" ahead) and the same WHEN-COMPILED table (printed page 988), and keeps 15.3.3.6.2's "a value from 00 to 23
inclusive" for the offset time formats. The inconsistency is unresolved in the next edition as drafted. The draft is not
held by cite.py, so these quotations are from its pdftotext rendering.

**GnuCOBOL agrees.** GnuCOBOL 3.2.0 under WSL, `DISPLAY FUNCTION CURRENT-DATE` with `TZ=Pacific/Kiritimati` printed
`2026121515131730+1400` (and `+1345` for Pacific/Chatham, `-1200` for Etc/GMT+12): the true offset, as Wise Owl reports it.

**Reading:** the addendum supports the determination; it does not reverse it. Whether to report this inconsistency
between §2023:15.21.3 RV1 and §2023:15.3.3.6.2 to the standards committee is the owner's (an outside communication).
