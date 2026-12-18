      *>--- conformance-case
      *> id: 2002-GR-13_16_33_3-14
      *> rules: [2002-GR-13.16.33.3-14]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.33.3 GR14 (LINE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SCREEN-LINE-NUMBER CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINEZERO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-LIN PIC 9(3) VALUE 0.
       SCREEN SECTION.
       01  SCR.
           05  LINE WS-LIN COLUMN 1 VALUE "X".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY SCR
           IF FUNCTION EXCEPTION-STATUS = "EC-SCREEN-LINE-NUMBER"
               DISPLAY "SET"
           ELSE
               DISPLAY "NOT SET"
           END-IF
           DISPLAY "DONE"
           STOP RUN.
