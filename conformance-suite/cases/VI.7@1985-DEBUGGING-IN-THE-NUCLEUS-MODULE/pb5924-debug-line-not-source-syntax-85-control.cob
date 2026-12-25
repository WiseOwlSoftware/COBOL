      *>--- conformance-case
      *> id: pb5924-debug-line-not-source-syntax-85-control
      *> rules: [1985-SR-VI.7.3-p2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5924-debug-line-not-source-syntax-85: the
      *> debugging line holds a statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGBADC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       OBJECT-COMPUTER. SUITE-COMPUTER.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "START".
      D    DISPLAY "DEBUGGING LINE".
           DISPLAY "END".
           STOP RUN.
