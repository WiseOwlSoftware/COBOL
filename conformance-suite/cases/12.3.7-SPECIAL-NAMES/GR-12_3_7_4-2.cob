      *>--- conformance-case
      *> id: GR-12_3_7_4-2
      *> rules: [GR-12.3.7.4-2, GR-8.3.2.2.4-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.3.7.4 GR2 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWSTAT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS SW-ONE
               ON STATUS IS SW1-ON
               OFF STATUS IS SW1-OFF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-COUNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF SW1-ON
               ADD 1 TO WS-COUNT
           END-IF
           IF SW1-OFF
               ADD 1 TO WS-COUNT
           END-IF
           IF WS-COUNT = 1
               DISPLAY "EXACTLY ONE STATUS"
           ELSE
               DISPLAY "BAD STATUS COUNT"
           END-IF
           IF (SW1-ON AND NOT SW1-OFF)
              OR (SW1-OFF AND NOT SW1-ON)
               DISPLAY "ON AND OFF EXCLUSIVE"
           ELSE
               DISPLAY "NOT EXCLUSIVE"
           END-IF
           STOP RUN.
