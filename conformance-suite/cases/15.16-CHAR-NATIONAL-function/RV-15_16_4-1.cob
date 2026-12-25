      *>--- conformance-case
      *> id: RV-15_16_4-1
      *> rules: [RV-15.16.4-1, RV-15.6-T21.10, RV-15.16.1-p1,
      *>    2014-RV-15.6-T22.9, 2014-RV-15.15.3-1, 2014-RV-15.15-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:15.16.4 RV1 (CHAR-NATIONAL function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHARNAT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS MYNAT.
       SPECIAL-NAMES.
           ALPHABET MYNAT FOR NATIONAL IS N"Q" N"R".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC N(1).
       PROCEDURE DIVISION.
           MOVE FUNCTION CHAR-NATIONAL(1) TO WS-N
           IF WS-N = N"Q"
               DISPLAY "POS1 Q"
           ELSE
               DISPLAY "POS1 OTHER"
           END-IF
           MOVE FUNCTION CHAR-NATIONAL(2) TO WS-N
           IF WS-N = N"R"
               DISPLAY "POS2 R"
           ELSE
               DISPLAY "POS2 OTHER"
           END-IF
           STOP RUN.
