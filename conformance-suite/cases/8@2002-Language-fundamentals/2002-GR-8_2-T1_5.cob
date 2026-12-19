      *>--- conformance-case
      *> id: 2002-GR-8_2-T1_5
      *> rules: [2002-GR-8.2-T1.5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.2 Table 1 row 5 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: 8.2 p13: "The locale categories LC_MESSAGES
      *> and LC_NUMERIC are not used directly by COBOL"; editing by
      *> PICTURE 9,999.99 yields 1,234.50 whatever any locale says; what
      *> the text leaves to the implementor, which this test does not
      *> show: 8.2 p6: "The implementor shall specify the manner in
      *> which the user default locale is defined". What the LC_NUMERIC
      *> category contains is left open, so a program can show only that
      *> SET LOCALE LC_NUMERIC is accepted; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NUM   PIC 9(4)V99 VALUE 1234.50.
       01  WS-ED    PIC 9,999.99.
       PROCEDURE DIVISION.
           SET LOCALE LC_NUMERIC TO USER-DEFAULT
           MOVE WS-NUM TO WS-ED
           DISPLAY WS-ED
           SET LOCALE LC_NUMERIC TO SYSTEM-DEFAULT
           MOVE WS-NUM TO WS-ED
           DISPLAY WS-ED
           STOP RUN.
