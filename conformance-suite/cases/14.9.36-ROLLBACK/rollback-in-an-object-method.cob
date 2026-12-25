      *>--- conformance-case
      *> id: rollback-in-an-object-method
      *> rules: [SR-14.9.36.3-1, SR-9.1.18.6-p1]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: rollback-in-an-object-method-control
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *>---
      *> §2023:14.9.36.3 SR1: "This statement shall not be specified in
      *> a recursive source element." Methods are always recursive
      *> (8.6.6). 9.1.18.6 also says that the statement is not
      *> permitted in the methods of a class, so no program breaks SR1
      *> alone here.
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
<<         ROLLBACK.
       END METHOD DOWORK.
       END OBJECT.
       END CLASS RBCLASS.
