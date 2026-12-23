      *>--- conformance-case
      *> id: 2002-SR-14_7_2_2-L3_3
      *> rules: [2002-SR-14.7.2.2-L3.3, 2014-SR-14.8.2.2-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.2.2 SRL3.3 (Returning items). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RES GROUP-USAGE NATIONAL.
          05 RES-A PIC N(2).
          05 RES-B PIC N(3).
       PROCEDURE DIVISION.
           CALL "SUBP" RETURNING RES
           IF RES-A = N"AB"
               DISPLAY "A AB"
           ELSE
               DISPLAY "A WRONG"
           END-IF
           IF RES-B = N"CDE"
               DISPLAY "B CDE"
           ELSE
               DISPLAY "B WRONG"
           END-IF
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC N(5).
       PROCEDURE DIVISION RETURNING R.
           MOVE N"ABCDE" TO R
           GOBACK.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
