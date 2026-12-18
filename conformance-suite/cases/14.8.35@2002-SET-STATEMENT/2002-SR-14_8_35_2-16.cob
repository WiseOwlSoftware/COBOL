      *>--- conformance-case
      *> id: 2002-SR-14_8_35_2-16
      *> rules: [2002-SR-14.8.35.2-16]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.35.2 SR16 (SET statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETHL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "HELLO".
       01 WS-N PIC 9 VALUE 0.
       SCREEN SECTION.
       01 SCR-1.
          05 SCR-F LINE 1 COLUMN 1 PIC X(5) FROM WS-A.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET SCR-F ATTRIBUTE HIGHLIGHT ON
           ADD 1 TO WS-N
           SET SCR-F ATTRIBUTE LOWLIGHT OFF
           ADD 1 TO WS-N
           SET SCR-F ATTRIBUTE HIGHLIGHT OFF BLINK ON
           ADD 1 TO WS-N
           DISPLAY "SETS DONE " WS-N
           STOP RUN.
