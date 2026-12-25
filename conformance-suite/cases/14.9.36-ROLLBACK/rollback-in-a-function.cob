      *>--- conformance-case
      *> id: rollback-in-a-function
      *> rules: [SR-14.9.36.3-1]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: rollback-in-a-function-control
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *>---
      *> §2023:14.9.36.3 SR1: "This statement shall not be specified in
      *> a recursive source element." The statement is in a function,
      *> and functions are always recursive.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RBMAIN.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM RBMAIN.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. RBFUNC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC 9.
       PROCEDURE DIVISION RETURNING RES.
       P2.
<<         ROLLBACK.
       END FUNCTION RBFUNC.
