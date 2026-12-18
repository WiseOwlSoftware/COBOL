      *>--- conformance-case
      *> id: 2002-SR-8_10-T1_29
      *> rules: [2002-SR-8.10-T1.29]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.10 Table 1 row 29 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCMONSET.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-AMT    PIC 9(4)V99 VALUE 1234.50.
       01  WS-ED     PIC 9(4).99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET LOCALE LC_MONETARY TO USER-DEFAULT
           DISPLAY "LC_MONETARY SET"
           MOVE WS-AMT TO WS-ED
           DISPLAY WS-ED
           SET LOCALE LC_MONETARY TO SYSTEM-DEFAULT
           DISPLAY "DONE"
           STOP RUN.
