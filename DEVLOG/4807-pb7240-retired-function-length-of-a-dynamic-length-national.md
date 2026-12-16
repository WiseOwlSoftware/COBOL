## Entry 4807 — 2026-12-15 17:24 PST — PB7240 retired: FUNCTION LENGTH of a dynamic-length national item is its byte count by RV6

The note claimed `FUNCTION LENGTH(D)` of `PIC N DYNAMIC LENGTH` holding N"abc" should be 3 (§2023:15.50.4 RV2). RV6 of the same
section returns a dynamic-length elementary item's current length in bytes, so 6 is correct, and the compiler already does that
on purpose (D-N8). A sibling table (fixed, literal, group, reference-modified, ANY LENGTH formal) found every operand matching
the spec, and `15.50.4-Returned-value-rules/pb7240_length_national_items` pins it from 2014. The note is retired, not a defect.
