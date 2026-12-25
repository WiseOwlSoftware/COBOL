      *>--- conformance-case
      *> id: rollback-in-recursive-program
      *> rules: [SR-14.9.36.3-1]
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: rollback-in-recursive-program-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RBREC IS RECURSIVE.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         ROLLBACK.
           DISPLAY "DONE".
           STOP RUN.
