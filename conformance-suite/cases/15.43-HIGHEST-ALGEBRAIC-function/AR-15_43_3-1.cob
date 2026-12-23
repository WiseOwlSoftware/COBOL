      *>--- conformance-case
      *> id: AR-15_43_3-1
      *> rules: [AR-15.43.3-1, 2014-AR-15.39.2-1, 2014-FMT-15.39.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:15.43.3 AR1 (HIGHEST-ALGEBRAIC function). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HALG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(3)V99 VALUE 1.
       01 B PIC 9(2) VALUE 5.
       01 C PIC ZZ9.99.
       01 D PIC S9V9 VALUE -1.
       01 E PIC 999.99.
       01 F PIC 99.
       01  F-E PIC Z9.
       PROCEDURE DIVISION.
           COMPUTE E = FUNCTION HIGHEST-ALGEBRAIC(A)
           DISPLAY E
           COMPUTE F = FUNCTION HIGHEST-ALGEBRAIC(B)
           MOVE F TO F-E
           DISPLAY F-E
           COMPUTE E = FUNCTION HIGHEST-ALGEBRAIC(C)
           DISPLAY E
           COMPUTE E = FUNCTION HIGHEST-ALGEBRAIC(D)
           DISPLAY E
           STOP RUN.
