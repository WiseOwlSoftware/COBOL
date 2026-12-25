      *>--- conformance-case
      *> id: 2002-RV-15_81-p2-2
      *> rules: [2002-RV-15.81-p2, 2014-RV-15.6-T22.87,
      *>    2014-RV-15.93-p2, 2002-RV-15.5-T22.76]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.81 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The type of YEAR-TO-YYYY is integer, so it may be
      *> an argument of MOD (arguments integer) and a subscript.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. YTYINT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ENT PIC X OCCURS 2100 VALUE "-".
       01 M PIC 9(4).
       01 M-E PIC ZZZ9.
       PROCEDURE DIVISION.
           COMPUTE M = FUNCTION MOD(FUNCTION YEAR-TO-YYYY(4 23 1995)
                                    10000)
           MOVE M TO M-E
           DISPLAY M-E
           MOVE "*" TO ENT (FUNCTION YEAR-TO-YYYY(60 50 2000) + 100)
           DISPLAY ENT (2060) ENT (2059)
           STOP RUN.
