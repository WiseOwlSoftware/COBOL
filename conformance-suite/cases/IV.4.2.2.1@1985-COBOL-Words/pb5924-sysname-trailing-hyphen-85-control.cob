      *>--- conformance-case
      *> id: pb5924-sysname-trailing-hyphen-85-control
      *> rules: [1985-SR-IV.4.2.2.1.2-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5924-sysname-trailing-hyphen-85: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYSNMH-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
