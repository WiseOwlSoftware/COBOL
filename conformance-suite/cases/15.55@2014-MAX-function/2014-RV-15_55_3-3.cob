      *>--- conformance-case
      *> id: 2014-RV-15_55_3-3
      *> rules: [2014-RV-15.55.3-3]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.55.3 RV3 (MAX function). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r24 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R072NAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC N(2) VALUE N"AB".
       01 B PIC N(4) VALUE N"AC".
       01 L PIC 9.
       01 LE PIC Z9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION LENGTH(FUNCTION MAX(A B)) TO L
           MOVE L TO LE
           DISPLAY "L1=" LE
           MOVE FUNCTION LENGTH(FUNCTION MAX(B A)) TO L
           MOVE L TO LE
           DISPLAY "L2=" LE
           MOVE N"AD" TO A
           MOVE FUNCTION LENGTH(FUNCTION MAX(A B)) TO L
           MOVE L TO LE
           DISPLAY "L3=" LE
           STOP RUN.
