      *>--- conformance-case
      *> id: 2002-FMT-14_8_7_1
      *> rules: [2002-FMT-14.8.7.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.7.1 (COMPUTE statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMPT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9.
       01 B PIC 9.
       01 C PIC 99.
       01  A-E PIC X.
       01  B-E PIC X.
       PROCEDURE DIVISION.
           COMPUTE A ROUNDED B = 7 / 2.
           MOVE A TO A-E
           DISPLAY A-E.
           MOVE B TO B-E
           DISPLAY B-E.
           COMPUTE C = 50 + 50
               ON SIZE ERROR DISPLAY "SIZE"
               NOT ON SIZE ERROR DISPLAY "OK"
           END-COMPUTE.
           STOP RUN.
