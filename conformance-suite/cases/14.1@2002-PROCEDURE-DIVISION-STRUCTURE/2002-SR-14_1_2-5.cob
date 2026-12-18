      *>--- conformance-case
      *> id: 2002-SR-14_1_2-5
      *> rules: [2002-SR-14.1.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.1.2 SR5 (Procedure division structure). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-RESULT PIC X(6).
       PROCEDURE DIVISION.
           MOVE SPACES TO WS-RESULT
           CALL "SUBPROG" RETURNING WS-RESULT
           DISPLAY WS-RESULT
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-RET PIC X(6).
       01 LS-RET-R REDEFINES LS-RET.
          05 LS-A PIC X(3).
          05 LS-B PIC X(3).
       PROCEDURE DIVISION RETURNING LS-RET.
           MOVE "ABC" TO LS-A
           MOVE "DEF" TO LS-B
           GOBACK.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
