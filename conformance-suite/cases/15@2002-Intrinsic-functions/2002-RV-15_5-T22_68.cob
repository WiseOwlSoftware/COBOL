      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_68
      *> rules: [2002-RV-15.5-T22.68]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 68 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TDATE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9.
       01  R-E PIC X.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION TEST-DATE-YYYYMMDD(20000229)
           MOVE R TO R-E
           DISPLAY R-E
           COMPUTE R = FUNCTION TEST-DATE-YYYYMMDD(20020229)
           IF R = 0
               DISPLAY "ZERO"
           ELSE
               DISPLAY "NONZERO"
           END-IF
           STOP RUN.
