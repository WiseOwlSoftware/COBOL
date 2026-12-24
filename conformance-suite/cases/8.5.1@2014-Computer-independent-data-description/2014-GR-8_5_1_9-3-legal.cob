      *>--- conformance-case
      *> id: 2014-GR-8_5_1_9-3-legal
      *> rules: [2014-GR-8.5.1.9-3]
      *> accept: [2014]
      *> requires: [2014-A.4.4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.5.1.9 GR3 (Computer independent data description). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r7 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S11BD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GA.
           05 DA PIC X(3).
           05 DD PIC X DYNAMIC LENGTH.
           05 DB PIC X(2).
       01 GB.
           05 EA PIC X(3).
           05 ED PIC X DYNAMIC LENGTH.
           05 EB PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "abc" TO DA
           MOVE "de" TO DB
           MOVE "xyz" TO DD
           MOVE GA TO GB.
           DISPLAY "[" EA "][" ED "][" EB "]".
           STOP RUN.
