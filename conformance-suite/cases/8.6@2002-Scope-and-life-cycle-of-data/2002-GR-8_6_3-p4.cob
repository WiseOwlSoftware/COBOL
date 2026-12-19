      *>--- conformance-case
      *> id: 2002-GR-8_6_3-p4
      *> rules: [2002-GR-8.6.3-p4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.6.3 p4 (Scope and life cycle of data). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           CALL "SUBP"
           CALL "SUBP"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 0.
       01  LS-N-E PIC X.
       01  WS-N-E PIC X.
       LOCAL-STORAGE SECTION.
       01 LS-N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           ADD 1 TO WS-N
           ADD 1 TO LS-N
           MOVE LS-N TO LS-N-E
           MOVE WS-N TO WS-N-E
           DISPLAY "LS=" LS-N-E " WS=" WS-N-E
           GOBACK.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
