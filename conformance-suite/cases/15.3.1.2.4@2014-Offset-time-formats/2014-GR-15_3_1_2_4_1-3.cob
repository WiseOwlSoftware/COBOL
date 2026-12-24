      *>--- conformance-case
      *> id: 2014-GR-15_3_1_2_4_1-3
      *> rules: [2014-GR-15.3.1.2.4.1-3, 2014-GR-15.3.1.2.4.1-p3,
      *>    2014-GR-15.3.1.2.4.1-p4, 2014-GR-15.3.1.2.4.1-p5,
      *>    2014-RV-15.85.3-1]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> §2014:15.3.1.2.4.1 GR3 (Offset time formats). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 repair-r1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OFF0.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(4).
       01  R-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hhmmss+hhmm"
               "12345600000") TO R
           MOVE R TO R-E
           DISPLAY "ZERO-SIGN-0000=" R-E
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hhmmss+hhmm"
               "12345600100") TO R
           MOVE R TO R-E
           DISPLAY "ZERO-SIGN-0100=" R-E
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hhmmss+hhmm"
               "12345600001") TO R
           MOVE R TO R-E
           DISPLAY "ZERO-SIGN-0001=" R-E
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hh:mm:ss+hh:mm"
               "12:34:56000:00") TO R
           MOVE R TO R-E
           DISPLAY "EXT-ZERO-SIGN=" R-E
           STOP RUN.
