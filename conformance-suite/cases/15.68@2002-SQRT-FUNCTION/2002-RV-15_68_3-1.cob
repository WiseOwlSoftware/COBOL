      *>--- conformance-case
      *> id: 2002-RV-15_68_3-1
      *> rules: [2002-RV-15.68.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.68.3 RV1 (SQRT function). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SQRTSTD.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ARG-1     PIC 9(31) VALUE 1000000000000002000000000000001.
       01 RES-1     PIC 9(16).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE RES-1 ROUNDED = FUNCTION SQRT (ARG-1)
           DISPLAY RES-1
           STOP RUN.
