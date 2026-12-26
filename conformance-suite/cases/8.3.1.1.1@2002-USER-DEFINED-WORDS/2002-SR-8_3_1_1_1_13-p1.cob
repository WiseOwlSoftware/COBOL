      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1_1_13-p1
      *> rules: [2002-SR-8.3.1.1.1.13-p1, 2014-SR-8.3.1.1.1.13-p1,
      *>    2002-SR-8.5.1.2.1-p2, SR-8.5.1.3.2-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.1.13 p1 (User-defined words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVLNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       1 GRP.
           5 A1 PIC X VALUE "A".
           05 B1.
              7 C1 PIC X VALUE "B".
              07 D1 PIC X VALUE "C".
       01 G2.
           2 E1 PIC 9 VALUE 5.
             88 IS-FIVE VALUE 5.
       PROCEDURE DIVISION.
           DISPLAY GRP
           DISPLAY B1
           IF IS-FIVE
              DISPLAY "FIVE"
           ELSE
              DISPLAY "NOT FIVE"
           END-IF
           STOP RUN.
