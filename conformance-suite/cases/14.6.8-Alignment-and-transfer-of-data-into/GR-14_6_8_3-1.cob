      *>--- conformance-case
      *> id: GR-14_6_8_3-1
      *> rules: [GR-14.6.8.3-1, 2014-GR-14.6.8.2-1, GR-14.6.8.3-p1]
      *> accept: {from: 2014}
      *> requires: [A.3-22]
      *> source-format: fixed
      *>---
      *> §2023:14.6.8.3 GR1 (Alignment and transfer of data into data
      *> items). An output test: the program must translate and run at
      *> 2023 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTMOV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F-L   USAGE FLOAT-LONG.
       01 F-S   USAGE FLOAT-SHORT.
       01 SRC   PIC S9(3)V99 VALUE -12.5.
       01 E1    PIC -99.99.
       PROCEDURE DIVISION.
           MOVE SRC TO F-L
           MOVE F-L TO E1
           DISPLAY E1
           IF F-L = -12.5
              DISPLAY "LONG EQUAL"
           ELSE
              DISPLAY "LONG WRONG"
           END-IF
           MOVE 0.25 TO F-S
           IF F-S = 0.25
              DISPLAY "SHORT EQUAL"
           ELSE
              DISPLAY "SHORT WRONG"
           END-IF
           STOP RUN.
