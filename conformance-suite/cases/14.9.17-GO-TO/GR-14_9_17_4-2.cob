      *>--- conformance-case
      *> id: GR-14_9_17_4-2
      *> rules: [GR-14.9.17.4-2, 2014-GR-14.9.16.3-2,
      *>    2002-GR-14.8.16.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.17.4 GR2 (§2014:14.9.16.3 GR2, §2002:14.8.16.3 GR2):
      *> the value 1, 2 or 3 of identifier-1 selects the first, second
      *> or third procedure-name; 4 and 0 transfer nothing. BACK takes
      *> the value 1, then 2. Fails if a value selects another
      *> procedure or 4 is taken as 3.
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
