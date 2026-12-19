      *>--- conformance-case
      *> id: SR-14_9_28_3-4
      *> rules: [SR-14.9.28.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.28.3 SR4 (PERFORM statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PVIDX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-TAB VALUE "ABCDEFGH".
          05 T-EL PIC X OCCURS 8 INDEXED BY IX.
       01 WS-START PIC 9 VALUE 2.
       01 WS-STEP  PIC 9 VALUE 3.
       01 WS-OUT   PIC X(5) VALUE SPACES.
       01 WS-P     PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM VARYING IX FROM 1 BY 2 UNTIL IX > 5
               MOVE T-EL (IX) TO WS-OUT (WS-P:1)
               ADD 1 TO WS-P
           END-PERFORM
           DISPLAY WS-OUT (1:WS-P - 1)
           MOVE SPACES TO WS-OUT
           MOVE 1 TO WS-P
           PERFORM VARYING IX FROM WS-START BY WS-STEP
                   UNTIL IX > 5
               MOVE T-EL (IX) TO WS-OUT (WS-P:1)
               ADD 1 TO WS-P
           END-PERFORM
           DISPLAY WS-OUT (1:WS-P - 1)
           STOP RUN.
