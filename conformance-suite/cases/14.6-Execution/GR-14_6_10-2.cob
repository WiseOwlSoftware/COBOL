      *>--- conformance-case
      *> id: GR-14_6_10-2
      *> rules: [GR-14.6.10-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.10 GR2 (Execution). An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEDESC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "HELLO".
       01 WS-N PIC 9(3) VALUE 5.
       01 WS-TAB.
          05 WS-T PIC 9(2) OCCURS 2 TIMES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE WS-A TO WS-A
           DISPLAY WS-A
           ADD WS-N TO WS-N
           DISPLAY WS-N
           MULTIPLY WS-N BY WS-N
           DISPLAY WS-N
           COMPUTE WS-N = WS-N + WS-N
           DISPLAY WS-N
           MOVE 7 TO WS-T (1)
           ADD WS-T (1) TO WS-T (1)
           DISPLAY WS-T (1)
           STOP RUN.
