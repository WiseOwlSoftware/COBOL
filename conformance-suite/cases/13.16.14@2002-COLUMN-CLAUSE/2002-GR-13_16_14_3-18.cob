      *>--- conformance-case
      *> id: 2002-GR-13_16_14_3-18
      *> rules: [2002-GR-13.16.14.3-18]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.14.3 GR18 (COLUMN clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLZERO.
       >>TURN EC-SCREEN-STARTING-COLUMN CHECKING ON
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-COL PIC 99 VALUE 0.
       SCREEN SECTION.
       01 SCR.
          05 VALUE "HI" LINE 1 COLUMN WS-COL.
       PROCEDURE DIVISION.
       DECLARATIVES.
       COL-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-SCREEN-STARTING-COLUMN.
       COL-ERR-PARA.
           IF FUNCTION EXCEPTION-STATUS = "EC-SCREEN-STARTING-COLUMN"
               DISPLAY "EXCEPTION RAISED"
           END-IF.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           DISPLAY SCR
           DISPLAY "DONE"
           STOP RUN.
