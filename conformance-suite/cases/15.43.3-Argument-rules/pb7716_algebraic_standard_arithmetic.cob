      *>--- conformance-case
      *> id: pb7716_algebraic_standard_arithmetic
      *> rules: [AR-15.43.3-2, AR-15.58.3-2, 2014-AR-15.39.2-2,
      *>    2014-AR-15.54.2-2]
      *> accept: [2014]
      *> requires: [A.3-22, arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> The arguments §2014:15.39.2 AR2 and §2014:15.54.2 AR2 leave
      *> legal under ARITHMETIC IS STANDARD: a fixed-point item, a
      *> numeric-edited item, and FLOAT-LONG, which AR2 does not name.
      *> The values are the extremes of the description (§2014:15.39.3
      *> RV2, §2014:15.54.3 RV2): 999.99, -999.99, 99 and 0.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7716C.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P PIC S9(3)V99.
       01 Q PIC Z9.
       01 F USAGE FLOAT-LONG.
       01 E PIC -9(3).99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION HIGHEST-ALGEBRAIC (P) TO E DISPLAY "P " E
           MOVE FUNCTION LOWEST-ALGEBRAIC (P) TO E DISPLAY "P " E
           MOVE FUNCTION HIGHEST-ALGEBRAIC (Q) TO E DISPLAY "Q " E
           MOVE FUNCTION LOWEST-ALGEBRAIC (Q) TO E DISPLAY "Q " E
           IF FUNCTION HIGHEST-ALGEBRAIC (F) > 1.0E+30 AND
               FUNCTION LOWEST-ALGEBRAIC (F) < -1.0E+30
               DISPLAY "F OK" END-IF
           STOP RUN.
