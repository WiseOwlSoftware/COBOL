      *>--- conformance-case
      *> id: 2002-AR-15_47_2-1-legal
      *> rules: [2002-AR-15.47.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.47.2 AR1 (MAX function). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAXTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3) VALUE 12.
       01 B PIC 9(3) VALUE 345.
       01 C PIC 9(3) VALUE 7.
       01 R PIC 9(3).
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION MAX(A B C)
           DISPLAY R
           COMPUTE R = FUNCTION MAX(C A)
           DISPLAY R
           STOP RUN.
