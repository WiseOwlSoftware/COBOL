      *>--- conformance-case
      *> id: boolean-concatenation-of-164-positions-control
      *> rules: [2002-SR-8.8.3.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of
      *> boolean-concatenation-of-164-positions:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLCAT-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 1(164) VALUE
           BX"FFFFFFFFFFFFFFFFFFFF" & BX"FFFFFFFFFFFFFFFFFFFF".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "DONE"
           STOP RUN.
