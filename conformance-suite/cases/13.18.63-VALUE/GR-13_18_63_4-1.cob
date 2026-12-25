      *>--- conformance-case
      *> id: GR-13_18_63_4-1
      *> rules: [GR-13.18.63.4-1, 2014-GR-13.18.63.3-1]
      *> accept: {from: 2014}
      *> requires: [A.3-22]
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.4 GR1 (VALUE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F-L USAGE FLOAT-LONG VALUE 2.5.
       01 F-S USAGE FLOAT-SHORT VALUE 0.1.
       01 F-E USAGE FLOAT-EXTENDED VALUE 0.2.
       01 D PIC 9.9.
       PROCEDURE DIVISION.
           COMPUTE D ROUNDED = F-L
           DISPLAY D
           IF F-L > 2.49 AND F-L < 2.51
               DISPLAY "LONG OK"
           ELSE
               DISPLAY "LONG BAD"
           END-IF
           IF F-S > 0.09 AND F-S < 0.11
               DISPLAY "SHORT OK"
           ELSE
               DISPLAY "SHORT BAD"
           END-IF
           IF F-E > 0.19 AND F-E < 0.21
               DISPLAY "EXTENDED OK"
           ELSE
               DISPLAY "EXTENDED BAD"
           END-IF
           STOP RUN.
