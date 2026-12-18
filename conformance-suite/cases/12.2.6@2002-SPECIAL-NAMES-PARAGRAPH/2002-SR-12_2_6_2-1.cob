      *>--- conformance-case
      *> id: 2002-SR-12_2_6_2-1
      *> rules: [2002-SR-12.2.6.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.6.2 SR1 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRTPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURSOR IS WS-CURSOR
           CRT STATUS IS WS-CRT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CURSOR PIC 9(4).
       01 WS-CRT PIC X(4).
       PROCEDURE DIVISION.
           MOVE 0102 TO WS-CURSOR
           MOVE "0000" TO WS-CRT
           DISPLAY WS-CURSOR
           DISPLAY WS-CRT
           DISPLAY "CURSOR AND CRT STATUS OK"
           STOP RUN.
