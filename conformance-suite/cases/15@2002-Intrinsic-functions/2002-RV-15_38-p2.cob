      *>--- conformance-case
      *> id: 2002-RV-15_38-p2
      *> rules: [2002-RV-15.38-p2, 2014-RV-15.6-T22.39,
      *>    2014-RV-15.45-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.38 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> 15.38 (INTEGER-PART): 'The type of this function is integer',
      *> so it may stand where an integer is required: FACTORIAL's Int1,
      *> a reference-modifier position; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTFTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TEXT  PIC X(7) VALUE "ABCDEFG".
       01 WS-E     PIC -(5)9.
       PROCEDURE DIVISION.
           COMPUTE WS-E = FUNCTION FACTORIAL(FUNCTION INTEGER-PART(4.5))
           DISPLAY WS-E
           DISPLAY WS-TEXT(FUNCTION INTEGER-PART(2.9):1)
           STOP RUN.
