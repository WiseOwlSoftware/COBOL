      *>--- conformance-case
      *> id: 2002-GR-14_1_3-7
      *> rules: [2002-GR-14.1.3-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.1.3 GR7 (Procedure division structure). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 9999 TO WS-R
           CALL "SUBPROG" RETURNING WS-R
           DISPLAY "R=" WS-R
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-R PIC 9(4).
       PROCEDURE DIVISION RETURNING LS-R.
       SUB-PARA.
           MOVE 7 TO LS-R
           GOBACK.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
