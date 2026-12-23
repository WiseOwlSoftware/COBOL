      *>--- conformance-case
      *> id: 2002-GR-15_1-5-2
      *> rules: [2002-GR-15.1-5, 2014-GR-15.2-5]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.1 GR5 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> An integer function (INTEGER) has no digits to the right of
      *> the decimal point, so it is admitted where an integer is
      *> required (BOOLEAN-OF-INTEGER argument-1, 15.11.2 AR1), with the
      *> operational sign kept (INTEGER(-5.5) = -6).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTFN2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 1(4).
       01 E PIC -9.
       PROCEDURE DIVISION.
           MOVE FUNCTION BOOLEAN-OF-INTEGER(FUNCTION INTEGER(5.7) 4)
               TO B
           DISPLAY B
           COMPUTE E = FUNCTION INTEGER(-5.5)
           DISPLAY E
           STOP RUN.
