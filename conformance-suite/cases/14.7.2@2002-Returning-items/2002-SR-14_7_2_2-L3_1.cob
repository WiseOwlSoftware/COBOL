      *>--- conformance-case
      *> id: 2002-SR-14_7_2_2-L3_1
      *> rules: [2002-SR-14.7.2.2-L3.1, 2014-SR-14.8.2.2-p2]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *>---
      *> §2002:14.7.2.2 SRL3.1 (Returning items). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC Z(4)9.99 LOCALE SIZE IS 20.
       PROCEDURE DIVISION.
           CALL "SUBP" RETURNING X
           DISPLAY "MATCHED"
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC Z(4)9.99 LOCALE SIZE IS 20.
       PROCEDURE DIVISION RETURNING R.
           MOVE 5 TO R
           EXIT PROGRAM.
       END PROGRAM SUBP.
