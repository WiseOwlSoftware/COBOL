      *>--- conformance-case
      *> id: rollback-in-a-function-control
      *> rules: [SR-14.9.36.3-1]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *>---
      *> §2023:14.9.36.3 SR1: "This statement shall not be specified in
      *> a recursive source element." The program without the
      *> violation; the control of rollback-in-a-function.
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
           CONTINUE.
       END FUNCTION RBFUNC.
