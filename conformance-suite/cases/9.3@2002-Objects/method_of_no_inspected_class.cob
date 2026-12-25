      *>--- conformance-case
      *> id: method_of_no_inspected_class
      *> rules: [2002-GR-9.3.5-L2.2]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:9.3.5 GRL2.2: each inherited class upward is inspected
      *> until one defines the method or "all inherited classes have
      *> been inspected without finding such a method", and then "the
      *> EC-OO-METHOD exception condition is set to exist". The object
      *> is of class NCB, which inherits NCA, which inherits BASE. The
      *> method ONE is found in NCA. No class has NOSUCH: the reference
      *> is universal, so the name is resolved when the statement is
      *> executed, the USE procedure of the condition displays its name,
      *> and the statement after the INVOKE follows.
       >>TURN EC-OO-METHOD CHECKING ON
       IDENTIFICATION DIVISION.
       CLASS-ID. NCA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. ONE.
       PROCEDURE DIVISION.
           DISPLAY "ONE OF NCA".
       END METHOD ONE.
       END OBJECT.
       END CLASS NCA.
       IDENTIFICATION DIVISION.
       CLASS-ID. NCB INHERITS FROM NCA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS NCA.
       END CLASS NCB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOMETH.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS NCB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE NCB.
       01 U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-METHOD.
       D-P.
           DISPLAY "RAISED " FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M-S SECTION.
       M-P.
           INVOKE NCB "NEW" RETURNING O
           SET U TO O
           INVOKE U "ONE"
           INVOKE U "NOSUCH"
           DISPLAY "AFTER"
           STOP RUN.
       END PROGRAM NOMETH.
