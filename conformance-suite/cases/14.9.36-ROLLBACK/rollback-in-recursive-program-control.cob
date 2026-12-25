      *>--- conformance-case
      *> id: rollback-in-recursive-program-control
      *> rules: [SR-14.9.36.3-1]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *>---
      *> The control of
      *> rollback-in-recursive-program:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RBREC-C IS RECURSIVE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CONTINUE.
           DISPLAY "DONE".
           STOP RUN.
