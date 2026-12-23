      *>--- conformance-case
      *> id: SR-8_4_2_2_1-4
      *> rules: [SR-8.4.2.2.1-4, GR-8.4.1-p1, 2014-SR-8.4.1.1-4,
      *>    2014-SR-8.4.1.1-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:8.4.2.2.1 SR4 (Qualification). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. QUALT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-REC TYPEDEF.
          05 FLD PIC X(5).
          05 OTHER-FLD PIC X(3).
       01 W-REC.
          05 FLD PIC X(5) VALUE "WORKS".
          05 W-NUM PIC 9(2) VALUE 7.
       PROCEDURE DIVISION.
           DISPLAY FLD
           MOVE "MOVED" TO FLD
           DISPLAY FLD
           DISPLAY W-REC
           GOBACK.
