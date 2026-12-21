      *>--- conformance-case
      *> id: SR-13_18_38_3-31
      *> rules: [SR-13.18.38.3-31]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.38.3 SR31 (OCCURS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCKEY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-N            PIC 9 VALUE 5.
       01  TBL.
           05  ENT OCCURS 1 TO 5 TIMES DEPENDING ON WS-N
                   ASCENDING KEY IS K
                   INDEXED BY IX.
               10  K       PIC 99.
               10  V       PIC X.
       PROCEDURE DIVISION.
           MOVE 10 TO K (1)
           MOVE "A" TO V (1)
           MOVE 20 TO K (2)
           MOVE "B" TO V (2)
           MOVE 30 TO K (3)
           MOVE "C" TO V (3)
           MOVE 40 TO K (4)
           MOVE "D" TO V (4)
           MOVE 50 TO K (5)
           MOVE "E" TO V (5)
           MOVE 3 TO WS-N
           SEARCH ALL ENT
               AT END DISPLAY "NF20"
               WHEN K (IX) = 20
                   DISPLAY V (IX)
           END-SEARCH
           SEARCH ALL ENT
               AT END DISPLAY "NF40"
               WHEN K (IX) = 40
                   DISPLAY V (IX)
           END-SEARCH
           STOP RUN.
