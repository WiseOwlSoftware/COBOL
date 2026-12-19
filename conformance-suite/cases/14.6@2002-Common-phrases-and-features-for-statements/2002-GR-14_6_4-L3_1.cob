      *>--- conformance-case
      *> id: 2002-GR-14_6_4-L3_1
      *> rules: [2002-GR-14.6.4-L3.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.6.4 GRL3.1 (Common phrases and features for
      *> statements). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPSZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 9 VALUE 0.
       01 E PIC S9 VALUE -1.
       01 R PIC 9(4) VALUE 7.
       01  R-E PIC ZZZ9.
       PROCEDURE DIVISION.
           COMPUTE R = B ** E
               ON SIZE ERROR DISPLAY "SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "NO SIZE ERROR"
           END-COMPUTE
           MOVE R TO R-E
           DISPLAY R-E
           STOP RUN.
