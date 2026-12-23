      *>--- conformance-case
      *> id: 2014-RV-15_85-p2
      *> rules: [2014-RV-15.85-p2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.85 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r35 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TFDINT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(3).
       01 E PIC ZZ9.
       01 T PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION FACTORIAL(FUNCTION
           TEST-FORMATTED-DATETIME("YYYYMMDD" "20051314"))
           MOVE R TO E
           DISPLAY E
           DISPLAY T(FUNCTION TEST-FORMATTED-DATETIME
           ("YYYYMMDD" "20240101") + 2 : 1)
           STOP RUN.
