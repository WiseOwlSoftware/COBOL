      *>--- conformance-case
      *> id: 2002-GR-8_6_2-p8
      *> rules: [2002-GR-8.6.2-p8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.6.2 p8 (Scope and life cycle of data). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(4) VALUE "MAIN".
       PROCEDURE DIVISION.
           CALL "SUBP"
           DISPLAY WS-X
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(4) VALUE "INIT".
       PROCEDURE DIVISION.
           DISPLAY WS-X
           MOVE "SUBP" TO WS-X
           DISPLAY WS-X
           EXIT PROGRAM.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
