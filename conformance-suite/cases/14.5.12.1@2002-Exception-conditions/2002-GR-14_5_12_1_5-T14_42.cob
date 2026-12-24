      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_42
      *> rules: [2002-GR-14.5.12.1.5-T14.42]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 42 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: Table 14 row 42: EC-LOCALE-MISSING | Fatal |
      *> The specified locale is not available; what the text leaves to
      *> the implementor, which this test does not show: "The specified
      *> locale is not available": which locales exist, the system
      *> default included, is left to the implementation and its
      *> environment. No portable program can make a locale surely
      *> missing, or surely present; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       >>TURN EC-LOCALE-MISSING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCMISS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       LOC-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE-MISSING.
       LOC-ERR-PARA.
           DISPLAY "LOCALE MISSING".
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           IF WS-FLAG = "Y"
               SET LOCALE LC_ALL TO SYSTEM-DEFAULT
           END-IF
           DISPLAY "DONE"
           STOP RUN.
