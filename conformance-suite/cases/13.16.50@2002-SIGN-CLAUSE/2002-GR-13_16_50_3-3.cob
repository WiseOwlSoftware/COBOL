      *>--- conformance-case
      *> id: 2002-GR-13_16_50_3-3
      *> rules: [2002-GR-13.16.50.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.50.3 GR3 (SIGN clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIGNPREC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GRP SIGN IS LEADING SEPARATE CHARACTER.
           05  A PIC S99.
           05  B PIC S99 SIGN IS TRAILING SEPARATE CHARACTER.
       01  A-E PIC +99.
       01  B-E PIC 99+.
       PROCEDURE DIVISION.
           MOVE -12 TO A
           MOVE -34 TO B
           MOVE A TO A-E
           DISPLAY A-E
           MOVE B TO B-E
           DISPLAY B-E
           DISPLAY GRP
           STOP RUN.
