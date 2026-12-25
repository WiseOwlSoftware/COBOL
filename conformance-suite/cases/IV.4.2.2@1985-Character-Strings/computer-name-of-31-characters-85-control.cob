      *>--- conformance-case
      *> id: computer-name-of-31-characters-85-control
      *> rules: [1985-SR-IV.4.2.2.1-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of
      *> computer-name-of-31-characters-85:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNAME31C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
