      *>--- conformance-case
      *> id: 2002-SR-13_14_2-20
      *> rules: [2002-SR-13.14.2-20]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR20 (Data description entry). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. THRUTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9.
          88 IN-THROUGH VALUE 2 THROUGH 5.
          88 IN-THRU VALUE 2 THRU 5.
       01 WS-A PIC X.
       01 WS-B PIC X.
       01  WS-N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO WS-N
           PERFORM SHOW-IT
           MOVE 2 TO WS-N
           PERFORM SHOW-IT
           MOVE 5 TO WS-N
           PERFORM SHOW-IT
           MOVE 7 TO WS-N
           PERFORM SHOW-IT
           STOP RUN.
       SHOW-IT.
           IF IN-THROUGH
               MOVE "Y" TO WS-A
           ELSE
               MOVE "N" TO WS-A
           END-IF
           IF IN-THRU
               MOVE "Y" TO WS-B
           ELSE
               MOVE "N" TO WS-B
           END-IF
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E " " WS-A " " WS-B.
