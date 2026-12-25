      *>--- conformance-case
      *> id: rollback-in-program-of-a-recursive-one-control
      *> rules: [SR-14.9.36.3-1]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *>---
      *> §2023:14.9.36.3 SR1: "This statement shall not be specified in
      *> a recursive source element." The program without the
      *> violation; the control of
      *> rollback-in-program-of-a-recursive-one.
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
           CONTINUE.
       END PROGRAM RBINNER.
       END PROGRAM RBOUTER.
