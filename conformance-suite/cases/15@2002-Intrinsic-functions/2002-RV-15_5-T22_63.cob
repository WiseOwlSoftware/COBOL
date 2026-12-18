      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_63
      *> rules: [2002-RV-15.5-T22.63]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 63 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SQRTT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3) VALUE 144.
       01 R PIC 9V9.
       01 E PIC 9.9.
       PROCEDURE DIVISION.
           IF FUNCTION SQRT(N) > 11.99 AND FUNCTION SQRT(N) < 12.01
              DISPLAY "SQRT 144 OK"
           ELSE
              DISPLAY "SQRT 144 BAD"
           END-IF
           COMPUTE R ROUNDED = FUNCTION SQRT(2.25)
           MOVE R TO E
           DISPLAY E
           STOP RUN.
