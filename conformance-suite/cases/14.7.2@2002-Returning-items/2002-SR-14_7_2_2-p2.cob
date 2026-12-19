      *>--- conformance-case
      *> id: 2002-SR-14_7_2_2-p2
      *> rules: [2002-SR-14.7.2.2-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.2.2 p2 (Returning items). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: Same
      *> PICTURE, USAGE and SIGN on both returning items is the
      *> permitted form, but DISPLAY WS-R shows an unedited numeric
      *> item, which the suite's portability rules forbid; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC S9(4) SIGN LEADING SEPARATE.
       01 WS-E PIC -9999.
       PROCEDURE DIVISION.
           CALL "SUBP" RETURNING WS-R
           MOVE WS-R TO WS-E
           DISPLAY WS-E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R PIC S9(4) SIGN LEADING SEPARATE.
       PROCEDURE DIVISION RETURNING LK-R.
           MOVE -42 TO LK-R
           GOBACK.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
