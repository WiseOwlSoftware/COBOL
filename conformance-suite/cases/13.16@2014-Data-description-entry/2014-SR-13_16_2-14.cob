      *>--- conformance-case
      *> id: 2014-SR-13_16_2-14
      *> rules: [2014-SR-13.16.2-14, 2002-SR-13.14.2-13, SR-13.16.3-14,
      *>    2002-FMT-13.14.1, FMT-13.16.2]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2014:13.16.2 SR14 (Data description entry). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14V.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF PIC 9(3).
       01  TX TYPEDEF PIC X(3).
       01  OUT1 PIC 9(3) VALUE 0.
       01  FLAG PIC X.
       01  R.
           05  A TYPE TX CLASS IS ALPHABETIC.
           05  B TYPE T DEFAULT 7.
           05  C TYPE T DESTINATION OUT1.
           05  D TYPE T INVALID WHEN D = 0.
           05  E TYPE T OCCURS 2 VARYING K DEFAULT K.
       01  S TYPE TX VALIDATE-STATUS "E" WHEN ERROR FOR A.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "123" TO A(1:3).
           VALIDATE R.
           DISPLAY "OK".
           STOP RUN.
