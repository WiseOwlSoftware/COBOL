      *>--- conformance-case
      *> id: GR-13_18_63_4-20
      *> rules: [GR-13.18.63.4-20]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.63.4 GR20 (VALUE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETFALSE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-FLAG PIC X VALUE 'Y'.
           88  FLAG-ON VALUE 'Y' 'T' WHEN SET TO FALSE 'N'.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET FLAG-ON TO FALSE
           DISPLAY 'AFTER SET FALSE: ' WS-FLAG
           IF FLAG-ON
               DISPLAY 'N IS TRUE'
           ELSE
               DISPLAY 'N IS FALSE'
           END-IF
           MOVE 'X' TO WS-FLAG
           IF FLAG-ON
               DISPLAY 'X IS TRUE'
           ELSE
               DISPLAY 'X IS FALSE'
           END-IF
           MOVE 'T' TO WS-FLAG
           IF FLAG-ON
               DISPLAY 'T IS TRUE'
           ELSE
               DISPLAY 'T IS FALSE'
           END-IF
           SET FLAG-ON TO TRUE
           DISPLAY 'AFTER SET TRUE: ' WS-FLAG
           STOP RUN.
