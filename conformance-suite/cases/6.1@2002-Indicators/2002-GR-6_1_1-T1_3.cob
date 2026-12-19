      *>--- conformance-case
      *> id: 2002-GR-6_1_1-T1_3
      *> rules: [2002-GR-6.1.1-T1.3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.1.1 Table 1 row 3 (Indicators). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Debugging lines compile when WITH DEBUGGING MODE is given, so
      *> WS-N becomes 2. But DISPLAY WS-N shows an unedited numeric
      *> item, which breaks the portability rule; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGIND.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 0.
       01 WS-E PIC Z.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 1 TO WS-N
      D    ADD 1 TO WS-N
      D    DISPLAY "DEBUG LINE"
           MOVE WS-N TO WS-E
           DISPLAY WS-E
           STOP RUN.
