      *>--- conformance-case
      *> id: rollback-in-an-object-method-control
      *> rules: [SR-14.9.36.3-1, SR-9.1.18.6-p1]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *>---
      *> §2023:14.9.36.3 SR1: "This statement shall not be specified in
      *> a recursive source element." The program without the
      *> violation; the control of rollback-in-an-object-method.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RBMETHP.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM RBMETHP.
       IDENTIFICATION DIVISION.
       CLASS-ID. RBCLASS INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. DOWORK.
       PROCEDURE DIVISION.
       P2.
           CONTINUE.
       END METHOD DOWORK.
       END OBJECT.
       END CLASS RBCLASS.
