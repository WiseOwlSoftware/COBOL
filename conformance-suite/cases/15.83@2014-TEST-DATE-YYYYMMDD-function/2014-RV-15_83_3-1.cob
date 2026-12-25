      *>--- conformance-case
      *> id: 2014-RV-15_83_3-1
      *> rules: [2014-RV-15.83.3-1, 2002-RV-15.73.3-1, RV-15.90.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:15.83.3 RV1 (TEST-DATE-YYYYMMDD function). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r25 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R15833-1-BOUNDS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC 9.
       01 E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE T = FUNCTION TEST-DATE-YYYYMMDD(16009999)
           MOVE T TO E
           DISPLAY "16009999=" E
           COMPUTE T = FUNCTION TEST-DATE-YYYYMMDD(16010000)
           MOVE T TO E
           DISPLAY "16010000=" E
           COMPUTE T = FUNCTION TEST-DATE-YYYYMMDD(16010099)
           MOVE T TO E
           DISPLAY "16010099=" E
           COMPUTE T = FUNCTION TEST-DATE-YYYYMMDD(16010100)
           MOVE T TO E
           DISPLAY "16010100=" E
           COMPUTE T = FUNCTION TEST-DATE-YYYYMMDD(16010101)
           MOVE T TO E
           DISPLAY "16010101=" E
           COMPUTE T = FUNCTION TEST-DATE-YYYYMMDD(20231231)
           MOVE T TO E
           DISPLAY "20231231=" E
           COMPUTE T = FUNCTION TEST-DATE-YYYYMMDD(20231299)
           MOVE T TO E
           DISPLAY "20231299=" E
           COMPUTE T = FUNCTION TEST-DATE-YYYYMMDD(20231300)
           MOVE T TO E
           DISPLAY "20231300=" E
           COMPUTE T = FUNCTION TEST-DATE-YYYYMMDD(99999999)
           MOVE T TO E
           DISPLAY "99999999=" E
           COMPUTE T = FUNCTION TEST-DATE-YYYYMMDD(100000000)
           MOVE T TO E
           DISPLAY "100000000=" E
           STOP RUN.
