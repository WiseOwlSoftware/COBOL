      *>--- conformance-case
      *> id: 2002-RV-15_51-T1_3
      *> rules: [2002-RV-15.51-T1.3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.51 Table 1 row 3 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. IDXF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W VALUE "ABC".
          05 WE PIC X OCCURS 3 INDEXED BY WX.
       LINKAGE SECTION.
       01 R USAGE INDEX.
       PROCEDURE DIVISION RETURNING R.
           SET WX TO 2.
           SET R TO WX.
           EXIT FUNCTION.
       END FUNCTION IDXF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION IDXF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T VALUE "XYZ".
          05 E PIC X OCCURS 3 INDEXED BY X.
       PROCEDURE DIVISION.
           SET X TO FUNCTION IDXF.
           DISPLAY E(X).
           STOP RUN.
       END PROGRAM MAINP.
