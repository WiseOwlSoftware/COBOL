      *>--- conformance-case
      *> id: 2014-GR-8_8_1_3_1_1-p1
      *> rules: [2014-GR-8.8.1.3.1.1-p1]
      *> accept: [2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.8.1.3.1.1 p1 (Standard intermediate data item). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r29 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIDIBND.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B31 PIC 9(31) VALUE 9999999999999999999999999999999.
       01 T   PIC 9(28) VALUE 1000000000000000000000000000.
       01 S   PIC V9(27) VALUE .000000000000000000000000001.
       01 R   PIC 9 VALUE 7.
       01 E   PIC 9.
       PROCEDURE DIVISION.
      *> T is 10**27; T**32 * T**3 is 10**945; * 10**23 is 10**968.
           COMPUTE R = (((B31 * 10 + 9)
               * ((((T ** 4) ** 4) ** 2) * (T ** 3)
               * 100000000000000000000000))
               / ((((T ** 4) ** 4) ** 2) * (T ** 3)
               * 100000000000000000000000))
               - B31 * 10
               ON SIZE ERROR DISPLAY "MAX SIZE ERROR"
               NOT ON SIZE ERROR
                   MOVE R TO E
                   DISPLAY "MAX " E
           END-COMPUTE
           COMPUTE R = (B31 * 10 + 9)
               * ((((T ** 4) ** 4) ** 2) * (T ** 3)
               * 100000000000000000000000) * 2 * 0
               ON SIZE ERROR DISPLAY "OVER SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "OVER NO SIZE ERROR"
           END-COMPUTE
           COMPUTE R = ((((S ** 4) ** 4) ** 2) * (S ** 4)) * S * 0
               ON SIZE ERROR DISPLAY "MIN SIZE ERROR"
               NOT ON SIZE ERROR
                   MOVE R TO E
                   DISPLAY "MIN " E
           END-COMPUTE
           COMPUTE R = ((((S ** 4) ** 4) ** 2) * (S ** 4)) * S * .9
               ON SIZE ERROR DISPLAY "UNDER SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "UNDER NO SIZE ERROR"
           END-COMPUTE
           STOP RUN.
