      *>--- conformance-case
      *> id: GR-14_9_20_4-10
      *> rules: [GR-14.9.20.4-10, 2014-GR-14.9.19.3-9]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:14.9.20.4 GR10 (INITIALIZE statement). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNINIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP.
          05 G-NAME PIC X(4).
          05 TBL OCCURS DYNAMIC CAPACITY IN TBL-CAP TO 10.
             10 T-A PIC X(3).
             10 T-N PIC 99.
       01 WS-CAP PIC 99.
       01 IX PIC 99.
       01  WS-CAP-E PIC Z9.
       01  IX-E PIC Z9.
       01  T-N-E1 PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "NAME" TO G-NAME
           MOVE "AAA" TO T-A (1)
           MOVE 11 TO T-N (1)
           MOVE "BBB" TO T-A (2)
           MOVE 22 TO T-N (2)
           MOVE "CCC" TO T-A (3)
           MOVE 33 TO T-N (3)
           MOVE TBL-CAP TO WS-CAP
           MOVE WS-CAP TO WS-CAP-E
           DISPLAY "BEFORE CAP=" WS-CAP-E
           INITIALIZE GRP
           MOVE TBL-CAP TO WS-CAP
           MOVE WS-CAP TO WS-CAP-E
           DISPLAY "AFTER CAP=" WS-CAP-E
           DISPLAY "NAME=[" G-NAME "]"
           PERFORM VARYING IX FROM 1 BY 1 UNTIL IX > WS-CAP
              MOVE IX TO IX-E
              MOVE T-N (IX) TO T-N-E1
              DISPLAY "E" IX-E "=[" T-A (IX) "]" T-N-E1
           END-PERFORM
           STOP RUN.
