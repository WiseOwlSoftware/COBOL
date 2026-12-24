      *>--- conformance-case
      *> id: 2014-FMT-11_9_1
      *> rules: [2014-FMT-11.9.1]
      *> accept: [2014]
      *> requires: [2014-A.3-3, 2014-A.3-4, 2014-A.3-5, 2014-A.3-6, 2014-A.3-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:11.9.1 (OPTIONS paragraph). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPT6.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL
           DEFAULT ROUNDED MODE IS NEAREST-EVEN
           ENTRY-CONVENTION IS COBOL
           FLOAT-BINARY DEFAULT IS HIGH-ORDER-RIGHT
           FLOAT-DECIMAL DEFAULT IS BINARY-ENCODING HIGH-ORDER-RIGHT
           INTERMEDIATE ROUNDING IS NEAREST-EVEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION.
       P-1.
           COMPUTE R ROUNDED = 25 / 10.
           DISPLAY "R=" R(1:1).
           STOP RUN.
