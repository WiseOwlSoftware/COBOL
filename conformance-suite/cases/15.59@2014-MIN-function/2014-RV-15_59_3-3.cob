      *>--- conformance-case
      *> id: 2014-RV-15_59_3-3
      *> rules: [2014-RV-15.59.3-3]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.59.3 RV3 (MIN function). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r26 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> National MIN has the size of the selected argument.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRAFT073.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NS  PIC N(2) VALUE N"C".
       01  NL  PIC N(5) VALUE N"D".
       01  NB  PIC N(3) VALUE N"B".
       01  L   PIC 99.
       01  L-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH(FUNCTION MIN(NL NS)) TO L
           MOVE L TO L-E
           DISPLAY "N1=" L-E
           MOVE FUNCTION LENGTH(FUNCTION MIN(NL NB)) TO L
           MOVE L TO L-E
           DISPLAY "N2=" L-E
           STOP RUN.
