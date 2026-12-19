      *>--- conformance-case
      *> id: 2002-GR-10_1-p2
      *> rules: [2002-GR-10.1-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:10.1 p2 (Structured compilation group). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-VAL PIC 9(2) VALUE 5.
       01  WS-VAL-E PIC Z9.
       PROCEDURE DIVISION.
           DISPLAY "MAIN START"
           CALL "SUBPROG" USING WS-VAL
           MOVE WS-VAL TO WS-VAL-E
           DISPLAY "MAIN GOT " WS-VAL-E
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-VAL PIC 9(2).
       PROCEDURE DIVISION USING LK-VAL.
           ADD 10 TO LK-VAL
           DISPLAY "SUB RAN"
           GOBACK.
       END PROGRAM SUBPROG.
