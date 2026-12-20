      *>--- conformance-case
      *> id: 2002-RV-15_66_3-1
      *> rules: [2002-RV-15.66.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.66.3 RV1 (SIGN function). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIGNTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P   PIC S9(3) VALUE 25.
       01  Z   PIC S9(3) VALUE 0.
       01  N   PIC S9(3) VALUE -7.
       01  R   PIC 9.
       01  R-E PIC X.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION SIGN(P) + 1
           MOVE R TO R-E
           DISPLAY R-E
           COMPUTE R = FUNCTION SIGN(Z) + 1
           MOVE R TO R-E
           DISPLAY R-E
           COMPUTE R = FUNCTION SIGN(N) + 1
           MOVE R TO R-E
           DISPLAY R-E
           STOP RUN.
