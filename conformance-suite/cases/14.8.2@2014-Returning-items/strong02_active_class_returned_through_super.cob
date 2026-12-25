      *>--- conformance-case
      *> id: strong02_active_class_returned_through_super
      *> rules: [2014-SR-14.8.2.2-2, 2002-SR-14.7.2.2-2, GR-14.8.3.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.8.2.2 SR2 b), the same at §2002:14.7.2.2 and
      *> §2023:14.8.3.3, for a returning item described with
      *> ACTIVE-CLASS: "If the activated method is invoked with the
      *> predefined object reference SELF or SUPER, the sending object
      *> reference is described with an ACTIVE-CLASS phrase." So an
      *> item described with ACTIVE-CLASS may receive it: the method ME
      *> of the superclass returns the object it is invoked for, which
      *> is the object of the subclass itself.
      *> A compiler that takes the sending item for one of the class
      *> S02SUP refuses the INVOKE.
       IDENTIFICATION DIVISION.
       CLASS-ID. S02SUP INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. ME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING L.
       ME-P.
           SET L TO SELF.
       END METHOD ME.
       END OBJECT.
       END CLASS S02SUP.
       IDENTIFICATION DIVISION.
       CLASS-ID. S02SUB INHERITS FROM S02SUP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S02SUP.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. ASK.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 Z USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION.
       ASK-P.
           INVOKE SUPER "ME" RETURNING Z
           IF Z = SELF
               DISPLAY "THE SAME OBJECT"
           ELSE
               DISPLAY "ANOTHER OBJECT"
           END-IF.
       END METHOD ASK.
       END OBJECT.
       END CLASS S02SUB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02SUM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S02SUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE S02SUB.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE S02SUB "NEW" RETURNING O
           INVOKE O "ASK"
           STOP RUN.
       END PROGRAM S02SUM.
