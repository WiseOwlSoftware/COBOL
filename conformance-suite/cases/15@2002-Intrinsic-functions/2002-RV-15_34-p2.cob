      *>--- conformance-case
      *> id: 2002-RV-15_34-p2
      *> rules: [2002-RV-15.34-p2, 2014-RV-15.6-T22.34,
      *>    2014-RV-15.40-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.34 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WEAK:
      *> §15.34 p2: the type of INTEGER is integer; Int arguments
      *> require 'an arithmetic expression that will always result in an
      *> integer value'. A refmod length shows only the value; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-STR PIC X(8) VALUE "ABCDEFGH".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-STR(FUNCTION FACTORIAL(FUNCTION INTEGER(3.9)):1)
           DISPLAY WS-STR(FUNCTION MOD(FUNCTION INTEGER(-2.5) 5):2)
           STOP RUN.
