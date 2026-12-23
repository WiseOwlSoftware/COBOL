      *>--- conformance-case
      *> id: 2002-RV-15_73-p2-2
      *> rules: [2002-RV-15.73-p2, 2014-RV-15.83-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.73 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:15.73 p2 + §2002:15.2 item 5: the function type is integer, so it is an integer argument (FACTORIAL argument-1). A numeric-typed function there is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTTYP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION FACTORIAL
               (FUNCTION TEST-DATE-YYYYMMDD(20020230)) TO R
           DISPLAY R
           STOP RUN.
