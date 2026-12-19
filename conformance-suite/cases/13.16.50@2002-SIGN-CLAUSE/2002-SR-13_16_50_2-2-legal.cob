      *>--- conformance-case
      *> id: 2002-SR-13_16_50_2-2-legal
      *> rules: [2002-SR-13.16.50.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.50.2 SR2 (SIGN clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SGNTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(3) USAGE DISPLAY
             SIGN LEADING SEPARATE VALUE -12.
       01 B PIC S9(3) USAGE DISPLAY
             SIGN TRAILING SEPARATE VALUE 5.
       01  A-E PIC +999.
       01  B-E PIC 999+.
       PROCEDURE DIVISION.
           MOVE A TO A-E
           DISPLAY A-E
           MOVE B TO B-E
           DISPLAY B-E
           ADD 20 TO A
           MOVE A TO A-E
           DISPLAY A-E
           SUBTRACT 9 FROM B
           MOVE B TO B-E
           DISPLAY B-E
           STOP RUN.
