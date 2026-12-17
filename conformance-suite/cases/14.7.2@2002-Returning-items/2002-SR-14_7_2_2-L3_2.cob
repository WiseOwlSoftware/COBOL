      *>--- conformance-case
      *> id: 2002-SR-14_7_2_2-L3_2
      *> rules: [2002-SR-14.7.2.2-L3.2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.2.2 SRL3.2 (Returning items). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G GROUP-USAGE BIT.
          05 G1 PIC 1(4) USAGE BIT.
          05 G2 PIC 1(4) USAGE BIT.
       PROCEDURE DIVISION.
           CALL "SUBP" RETURNING G
           IF G1 = B"1010"
              DISPLAY "G1 OK"
           ELSE
              DISPLAY "G1 BAD"
           END-IF
           IF G2 = B"0101"
              DISPLAY "G2 OK"
           ELSE
              DISPLAY "G2 BAD"
           END-IF
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION RETURNING R.
           MOVE B"10100101" TO R
           EXIT PROGRAM.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
