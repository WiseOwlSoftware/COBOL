      *>--- conformance-case
      *> id: 2014-SR-14_8_2_1-p4
      *> rules: [2014-SR-14.8.2.1-p4]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.8.2.1 p4 (Returning items). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r34 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 1.
       01 V.
          05 V1 PIC X.
          05 VT PIC X OCCURS 1 TO 4 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
           CALL "S" AS NESTED RETURNING V
           DISPLAY "DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(5).
       PROCEDURE DIVISION RETURNING R.
           MOVE "ABCDE" TO R
           GOBACK.
       END PROGRAM S.
       END PROGRAM MAINP.
