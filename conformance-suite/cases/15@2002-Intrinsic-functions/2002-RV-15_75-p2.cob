      *>--- conformance-case
      *> id: 2002-RV-15_75-p2
      *> rules: [2002-RV-15.75-p2, 2014-RV-15.6-T22.80,
      *>    2002-RV-15.5-T22.70]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.75 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> §15.75 (TEST-NUMVAL) p2: "The type of this function is
      *> integer." The test never uses TEST-NUMVAL, and line 11 runs
      *> past column 72; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTFTYP2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL-AREA VALUE "ABCDEFGHIJ".
           05  TBL-ENT PIC X OCCURS 10 TIMES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY TBL-ENT(FUNCTION TEST-NUMVAL("12A4") + 1)
           DISPLAY TBL-ENT(FUNCTION TEST-NUMVAL(" 12.5 ") + 1)
           DISPLAY TBL-AREA(1 : FUNCTION TEST-NUMVAL("12A4"))
           STOP RUN.
