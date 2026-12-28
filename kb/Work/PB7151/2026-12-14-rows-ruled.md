## PB7151 addendum (2026-12-14): the 28 rows that lost their portable witness are ruled, 19 implementor-only and 9 witnessed

A refuter (records in `conformance-suite/implementor-only-refutations/pb7151.jsonl`) tried to write a portable witness for
each of the 28 rows.

**UPHELD as implementor-only (19).** Each row's effect needs an implementor-name:
- external switches: GR-IV.4.5-p1, -p3; GR-VI.4.5.4-2, -3; GR-VI.6.3.1.4-p2; GR-VI.6.23.4-6; SR-VI.6.23.3-5;
  SR-VI.6.3.1.4-p1; SR-VI.4.5.3-1; SR-X.1.3.8-L4.3;
- mnemonic-names: SR-IV.4.2.2.1.1-L2.8, GR-IV.4.2.2.1.1-10;
- devices and features: SR-VI.6.5.3-1, SR-VI.4.5.3-2, SR-VII.4.7.3-3, -6;
- system-names: GR-IV.4.2.2.1.2-2, SR-IV.4.2.2.1.2-p3, GR-VI.4.4.4-1.

Each is entered in `implementor-only.json`. A withdrawn test that accepts 85 pins 15 of them. Four have no pin yet:
GR-VI.6.3.1.4-p2, GR-VI.6.23.4-6, SR-VI.6.23.3-5 and SR-VII.4.7.3-6. Their pins are Wise Owl-tree tests of its documented
switches and feature names.

**OVERTURNED, with portable witnesses (9).** Each new test passes on Wise Owl and on GnuCOBOL 3.2:
- `w85_pb7151_accept_formats` covers FMT-VI.6.5.2, GR-VI.6.5.4-1 and -5. It uses format 2 and format 1 with no FROM,
  reading the suite's standard input (design section 3.1). The format's FROM mnemonic-name points still need an
  implementor-name and stay owed.
- `w85_pb7151_ddiv_cond_name` covers SR-IV.4.2.2.1.1.1-p2: condition-names defined in the Data Division.
- `w85_pb7151_computer_name_placeholder` covers GR-IV.4.2.2.1.2-1, SR-IV.4.2.2.1.2-p1, SR-VI.4.3.3-1 and SR-VI.4.4.3-1,
  writing the placeholder in both paragraphs.
- `w85_pb7151_segment_limit_placeholder` covers SR-XVI.2.2.3-1: the placeholder with SEGMENT-LIMIT.

The lint refused one draft: `DISPLAY WS-CODE` of a numeric item. Its line is now printed by a comparison, with the same
output.

The four are now pinned by `w85_pb7151_pin_switch_status` (SWITCH-36 and UPSI-7 from their documented default, then SET ON and OFF; DOC-A.1-191) and `w85_pb7151_pin_write_feature` (C01 and CSP advancing a print file, its bytes in an expected file; DOC-A.1-190, -221, -222). Each fails its control run. With them, `obligations.py` reads 5 of 2921 observable rows unmet, with 50 implementor-only.
