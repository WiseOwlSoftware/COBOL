      *>--- conformance-case
      *> id: boolean-concatenation-of-164-positions
      *> rules: [2002-SR-8.8.3.2-3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [2002]}
      *> control: boolean-concatenation-of-164-positions-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLCAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  W PIC 1(160) VALUE
           BX"FFFFFFFFFFFFFFFFFFFF" & BX"FFFFFFFFFFFFFFFFFFFFF".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "DONE"
           STOP RUN.
