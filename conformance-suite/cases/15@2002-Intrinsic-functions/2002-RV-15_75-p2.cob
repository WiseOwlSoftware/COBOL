      *>--- conformance-case
      *> id: 2002-RV-15_75-p2
      *> rules: [2002-RV-15.75-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.75 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTFTYP2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL-AREA VALUE "ABCDEFGHIJ".
           05  TBL-ENT PIC X OCCURS 10 TIMES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY TBL-ENT(FUNCTION TEST-DATE-YYYYMMDD(20020229) + 1)
           DISPLAY TBL-ENT(FUNCTION TEST-DAY-YYYYDDD(2001366) + 1)
           DISPLAY TBL-AREA(FUNCTION YEAR-TO-YYYY(2, 50, 2002) - 2000 : 1)
           DISPLAY TBL-AREA(1 : FUNCTION TEST-DATE-YYYYMMDD(20020229))
           STOP RUN.
