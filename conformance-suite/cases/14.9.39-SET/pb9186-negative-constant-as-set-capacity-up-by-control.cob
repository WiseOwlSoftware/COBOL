      *>--- conformance-case
      *> id: pb9186-negative-constant-as-set-capacity-up-by-control
      *> rules: [SR-14.9.39.3-30, 2014-SR-14.9.35.2-30]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> Control of pb9186-negative-constant-as-set-capacity-up-by:
      *> integer-1 is nonnegative.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9186U.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT AS 1.
       01 T.
          05 E PIC 9 OCCURS DYNAMIC CAPACITY IN C FROM 1 TO 9.
       PROCEDURE DIVISION.
       MAIN-P.
           SET C UP BY K
           DISPLAY "DONE"
           STOP RUN.
