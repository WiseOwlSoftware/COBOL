      *>--- conformance-case
      *> id: 2002-GR-15-2
      *> rules: [2002-GR-15-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15 GR2 (Intrinsic functions). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3).
       01 A PIC X(5).
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION INTEGER(7.9) + 1
           DISPLAY N
           MOVE FUNCTION UPPER-CASE("abcde") TO A
           DISPLAY A
           COMPUTE N = FUNCTION LENGTH("ABC") * 2
           DISPLAY N
           STOP RUN.
