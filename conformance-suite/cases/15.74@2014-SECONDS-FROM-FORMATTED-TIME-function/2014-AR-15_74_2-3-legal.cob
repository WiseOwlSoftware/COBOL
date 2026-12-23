      *>--- conformance-case
      *> id: 2014-AR-15_74_2-3-legal
      *> rules: [2014-AR-15.74.2-3]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.74.2 AR3 (SECONDS-FROM-FORMATTED-TIME function). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r25 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SFNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(6)V99.
       01 E PIC ZZZZZ9.99.
       01 D PIC X(8) VALUE "20230101".
       01 T PIC X(6) VALUE "123456".
       01 N PIC N(6) VALUE N"123456".
       PROCEDURE DIVISION.
           COMPUTE R =
               FUNCTION SECONDS-FROM-FORMATTED-TIME(
               N"hhmmss" N)
           MOVE R TO E
           DISPLAY E
           STOP RUN.
