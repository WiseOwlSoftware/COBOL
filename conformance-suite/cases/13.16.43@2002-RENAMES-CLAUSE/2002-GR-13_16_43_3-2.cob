      *>--- conformance-case
      *> id: 2002-GR-13_16_43_3-2
      *> rules: [2002-GR-13.16.43.3-2, 2014-GR-13.18.45.3-2,
      *>    2014-FMT-13.18.45.1, GR-13.18.45.4-2, 2014-SR-13.18.45.2-4, SR-13.18.45.3-4,
      *>    2002-SR-13.16.43.2-4, 2002-FMT-13.16.43.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.43.3 GR2 (RENAMES clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RENTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 A1 PIC X(2) VALUE "AB".
          05 G1.
             10 B1 PIC X(2) VALUE "CD".
             10 C1 PIC X(2) VALUE "EF".
          05 D1 PIC X(2) VALUE "GH".
       66 R1 RENAMES A1 THRU G1.
       66 R2 RENAMES G1 THROUGH D1.
       PROCEDURE DIVISION.
           DISPLAY R1.
           DISPLAY R2.
           STOP RUN.
