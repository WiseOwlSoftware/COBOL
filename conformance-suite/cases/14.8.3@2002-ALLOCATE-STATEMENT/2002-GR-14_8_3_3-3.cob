      *>--- conformance-case
      *> id: 2002-GR-14_8_3_3-3
      *> rules: [2002-GR-14.8.3.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.3.3 GR3 (ALLOCATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALLOCMAX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N   PIC 99 VALUE 1.
       01 WS-I   PIC 999.
       01 PTR    USAGE POINTER.
       01 REC    BASED.
          05 R-HDR PIC X(4).
          05 R-TAB PIC X(3) OCCURS 1 TO 10 DEPENDING ON WS-N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ALLOCATE REC RETURNING PTR
           MOVE 10 TO WS-N
           MOVE "HEAD" TO R-HDR
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 10
              MOVE WS-I TO R-TAB (WS-I)
           END-PERFORM
           DISPLAY R-HDR
           DISPLAY R-TAB (1) R-TAB (10)
           FREE PTR
           STOP RUN.
