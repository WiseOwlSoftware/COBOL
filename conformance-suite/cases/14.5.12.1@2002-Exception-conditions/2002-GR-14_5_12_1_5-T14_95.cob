      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_95
      *> rules: [2002-GR-14.5.12.1.5-T14.95]
      *> accept: [2002]
      *> requires: [2002-B.3-1, 2002-B.3-2]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 95 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: Table 14 row 95: EC-SCREEN-ITEM-TRUNCATED |
      *> NF | Screen field too long for line; only a screen
      *> ACCEPT/DISPLAY can set it. Test also DISPLAYs unedited WS-NUM;
      *> what the text leaves to the implementor, which this test does
      *> not show: B.3 item 1: 'the screen section, the screen format of
      *> the ACCEPT statement, and the screen format of the DISPLAY
      *> statement are dependent on the functionality of the processor',
      *> so raising this condition is never portable (WiseOwl COBOL's
      *> determination: docs/CONFORMANCE.md row 2002-DOC-B.3-1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECSCRTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG PIC X VALUE "N".
       01 WS-NUM  PIC 9(3) VALUE 0.
       01 WS-ED   PIC ZZ9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SCR-TRUNC SECTION.
           USE AFTER EXCEPTION CONDITION EC-SCREEN-ITEM-TRUNCATED.
       SCR-TRUNC-PARA.
           MOVE "Y" TO WS-FLAG.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           ADD 5 TO WS-NUM
           MOVE WS-NUM TO WS-ED
           DISPLAY "NUM=" WS-ED
           DISPLAY "FLAG=" WS-FLAG
           STOP RUN.
