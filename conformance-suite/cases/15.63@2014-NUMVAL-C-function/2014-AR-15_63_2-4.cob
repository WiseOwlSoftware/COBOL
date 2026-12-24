      *>--- conformance-case
      *> id: 2014-AR-15_63_2-4
      *> rules: [2014-AR-15.63.2-4]
      *> accept: [2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.63.2 AR4 (NUMVAL-C function). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r26 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> With LOCALE, two currency strings in the unit are legal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRAFT073.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "F"
           CURRENCY SIGN IS "$".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N  PIC 9(5)V99.
       01  E  PIC ZZZZ9.99.
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION NUMVAL-C("1,234.50" LOCALE)
           MOVE N TO E
           DISPLAY "LOC=" E
           STOP RUN.
