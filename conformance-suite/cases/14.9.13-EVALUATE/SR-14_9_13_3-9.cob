      *>--- conformance-case
      *> id: SR-14_9_13_3-9
      *> rules: [SR-14.9.13.3-9]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.13.3 SR9 (EVALUATE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVALGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SUBJ PIC X(3) VALUE "BBB".
       01 WS-OBJ1.
          05 FILLER PIC X(2) VALUE "BB".
          05 FILLER PIC X(1) VALUE "B".
       01 WS-OBJ2.
          05 FILLER PIC X(3) VALUE "XYZ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           EVALUATE WS-SUBJ
               WHEN WS-OBJ2
                   DISPLAY "MATCH OBJ2"
               WHEN WS-OBJ1
                   DISPLAY "MATCH OBJ1"
               WHEN OTHER
                   DISPLAY "NO MATCH"
           END-EVALUATE
           MOVE "QQQ" TO WS-SUBJ
           EVALUATE WS-SUBJ
               WHEN WS-OBJ1
                   DISPLAY "MATCH OBJ1"
               WHEN WS-OBJ2
                   DISPLAY "MATCH OBJ2"
               WHEN OTHER
                   DISPLAY "NO MATCH"
           END-EVALUATE
           STOP RUN.
