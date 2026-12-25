      *>--- conformance-case
      *> id: rollback-in-program-of-a-recursive-one
      *> rules: [SR-14.9.36.3-1]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: rollback-in-program-of-a-recursive-one-control
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *>---
      *> §2023:14.9.36.3 SR1: "This statement shall not be specified in
      *> a recursive source element." The program that has the
      *> statement is contained in a recursive program, and the
      *> RECURSIVE clause makes the program and any programs contained
      *> within it recursive.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RBOUTER IS RECURSIVE.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "DONE".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RBINNER.
       PROCEDURE DIVISION.
       P2.
<<         ROLLBACK.
       END PROGRAM RBINNER.
       END PROGRAM RBOUTER.
