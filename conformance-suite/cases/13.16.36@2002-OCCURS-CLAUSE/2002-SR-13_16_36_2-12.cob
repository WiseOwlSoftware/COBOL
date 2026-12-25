      *>--- conformance-case
      *> id: 2002-SR-13_16_36_2-12
      *> rules: [2002-SR-13.16.36.2-12, 2014-SR-13.18.38.2-13,
      *>    SR-13.18.38.3-13]
      *> accept: {from: 2002}
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:13.16.36.2 SR12 (OCCURS clause). An output test: the
      *> program must translate and run at 2002 where the implementor
      *> supports the screen facility, the optional module A.4.2, and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCROCC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TAB.
          05 WS-NAME PIC X(4) OCCURS 3 TIMES.
       01 WS-I PIC 9.
       SCREEN SECTION.
       01 S-MAIN.
          05 S-FLD PIC X(4) OCCURS 3 TIMES FROM WS-NAME.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ALFA" TO WS-NAME (1)
           MOVE "BETA" TO WS-NAME (2)
           MOVE "GAMA" TO WS-NAME (3)
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 3
               DISPLAY WS-NAME (WS-I)
           END-PERFORM
           STOP RUN.
