      *>--- conformance-case
      *> id: 2002-GR-13_16_62_3-2
      *> rules: [2002-GR-13.16.62.3-2, 2014-GR-13.18.64.3-2,
      *>    GR-13.18.64.4-2]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.62.3 GR2 (VARYING clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VARYTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-TAB.
           05  WS-ENT PIC 9 OCCURS 3 TIMES
                   VARYING WS-VAR FROM 5 BY 2
                   VALUE 1.
       01  WS-I    PIC 9 VALUE 0.
       01  WS-ENT-E1 PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-TAB
           MOVE 7 TO WS-ENT (2)
           DISPLAY WS-TAB
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 3
               ADD WS-I TO WS-ENT (WS-I)
           END-PERFORM
           DISPLAY WS-TAB
           MOVE WS-ENT (3) TO WS-ENT-E1
           DISPLAY WS-ENT-E1
           STOP RUN.
