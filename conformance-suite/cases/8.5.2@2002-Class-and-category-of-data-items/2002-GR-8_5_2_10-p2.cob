      *>--- conformance-case
      *> id: 2002-GR-8_5_2_10-p2
      *> rules: [2002-GR-8.5.2.10-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2.10 p2 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> review pass of the suite-2002 stage 1 (kb/Work PB7257), its
      *> verdict on the earlier test WRONG: The test DISPLAYs WS-BACK,
      *> an unedited numeric item; its displayed form is the
      *> implementor's (14.9.11.4 GR1). The suite forbids this, so
      *> '[01250]' is not required; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMEDIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM   PIC 9(3)V99 VALUE 12.5.
       01 WS-ED    PIC ZZ9.99.
       01 WS-BACK  PIC 9(3)V99 VALUE ZERO.
       01 WS-OUT   PIC ZZ9.99.
       PROCEDURE DIVISION.
           MOVE WS-NUM TO WS-ED
           DISPLAY "[" WS-ED "]"
           MOVE WS-ED TO WS-BACK
           MOVE WS-BACK TO WS-OUT
           DISPLAY "[" WS-OUT "]"
           STOP RUN.
