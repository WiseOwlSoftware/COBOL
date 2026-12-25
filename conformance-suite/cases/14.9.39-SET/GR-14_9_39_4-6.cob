      *>--- conformance-case
      *> id: GR-14_9_39_4-6
      *> rules: [GR-14.9.39.4-6, GR-8.4.4.1-p2, 2014-GR-14.9.35.3-6]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.4 GR6 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETTRUE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CODE PIC X(3) VALUE SPACES.
          88 CODE-OK VALUE "BBB" "AAA" "CCC".
       01 WS-NUM PIC 99 VALUE 0.
          88 NUM-SET VALUE 7 THRU 9, 3.
       01  WS-NUM-E PIC Z9.
       PROCEDURE DIVISION.
           SET CODE-OK TO TRUE
           DISPLAY WS-CODE
           SET NUM-SET TO TRUE
           MOVE WS-NUM TO WS-NUM-E
           DISPLAY WS-NUM-E
           IF CODE-OK AND NUM-SET
               DISPLAY "BOTH TRUE"
           END-IF
           STOP RUN.
