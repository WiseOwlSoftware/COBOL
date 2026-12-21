      *>--- conformance-case
      *> id: GR-14_9_17_4-2
      *> rules: [GR-14.9.17.4-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.17.4 GR2 (GO TO statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GOTODEP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-IX   PIC 9 VALUE 0.
       01 WS-STEP PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       T1.
           MOVE 1 TO WS-STEP.
           MOVE 2 TO WS-IX.
           GO TO P1 P2 P3 DEPENDING ON WS-IX.
           DISPLAY "NO TRANSFER 2".
       T2.
           MOVE 2 TO WS-STEP.
           MOVE 3 TO WS-IX.
           GO TO P1 P2 P3 DEPENDING ON WS-IX.
           DISPLAY "NO TRANSFER 3".
       T3.
           MOVE 3 TO WS-STEP.
           MOVE 4 TO WS-IX.
           GO TO P1 P2 P3 DEPENDING ON WS-IX.
           DISPLAY "NO TRANSFER 4".
           MOVE 0 TO WS-IX.
           GO TO P1 P2 P3 DEPENDING ON WS-IX.
           DISPLAY "NO TRANSFER 0".
           STOP RUN.
       P1.
           DISPLAY "P1".
           GO TO BACK.
       P2.
           DISPLAY "P2".
           GO TO BACK.
       P3.
           DISPLAY "P3".
           GO TO BACK.
       BACK.
           GO TO T2 T3 DEPENDING ON WS-STEP.
           DISPLAY "BAD STEP".
           STOP RUN.
