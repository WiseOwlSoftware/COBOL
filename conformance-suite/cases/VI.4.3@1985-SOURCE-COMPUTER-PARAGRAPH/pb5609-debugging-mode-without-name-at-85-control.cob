      *>--- conformance-case
      *> id: pb5609-debugging-mode-without-name-at-85-control
      *> rules: [1985-FMT-VI.4.3.2, 1985-FMT-XV.2.1.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5609-debugging-mode-without-name-at-85: a
      *> computer-name stands before WITH DEBUGGING MODE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5609R8.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
