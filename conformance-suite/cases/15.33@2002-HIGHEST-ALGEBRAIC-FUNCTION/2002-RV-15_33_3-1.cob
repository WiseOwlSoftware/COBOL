      *>--- conformance-case
      *> id: 2002-RV-15_33_3-1
      *> rules: [2002-RV-15.33.3-1, 2014-RV-15.39-T1.4,
      *>    2002-RV-15.33-T1.4]
      *> accept: [2002, 2014]
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> §2002:15.33.3 RV1 (HIGHEST-ALGEBRAIC function). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HIALG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 PIC S999 VALUE 0.
       01 A2 PIC S9(4) BINARY VALUE 0.
       01 A3 PIC 99V9(3) VALUE 0.
       01 A4 PIC $**,**9.99 VALUE ZERO.
       01 R1 PIC 9(5).99.
       01 R2 PIC 9(5).999.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R1 = FUNCTION HIGHEST-ALGEBRAIC(A1)
           DISPLAY R1
           COMPUTE R1 = FUNCTION HIGHEST-ALGEBRAIC(A2)
           DISPLAY R1
           COMPUTE R2 = FUNCTION HIGHEST-ALGEBRAIC(A3)
           DISPLAY R2
           COMPUTE R1 = FUNCTION HIGHEST-ALGEBRAIC(A4)
           DISPLAY R1
           STOP RUN.
