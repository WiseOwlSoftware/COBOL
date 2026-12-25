      *>--- conformance-case
      *> id: 1985-GR-XII_3_4-5-control
      *> rules: [1985-GR-XII.3.4-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-GR-XII_3_4-5: the same program without the
      *> violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPL85C.
       PROCEDURE DIVISION.
           REPLACE ==XREP== BY ==DISPLAY==.
       MAIN-PARA.
           DISPLAY "START".
           XREP "MADE BY REPLACE".
           DISPLAY "OK".
           STOP RUN.
