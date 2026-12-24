      *>--- conformance-case
      *> id: 2002-RV-15_68_3-1
      *> rules: [2002-RV-15.68.3-1, 2014-RV-15.78.3-1]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:15.68.3 RV1 (SQRT function). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG: Output
      *> must avoid an unedited numeric DISPLAY. RV2: exact square root
      *> truncated to 32 digits, so SQRT of (10**15+1)**2 is exactly
      *> 1000000000000001; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SQRTSTD.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ARG-1     PIC 9(31) VALUE 1000000000000002000000000000001.
       01 RES-1     PIC 9(16).
       01 RES-E     PIC Z(15)9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE RES-1 = FUNCTION SQRT (ARG-1)
           MOVE RES-1 TO RES-E
           DISPLAY RES-E
           STOP RUN.
