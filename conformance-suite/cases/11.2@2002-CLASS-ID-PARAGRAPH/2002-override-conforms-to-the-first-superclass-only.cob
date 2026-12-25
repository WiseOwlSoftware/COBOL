      *>--- conformance-case
      *> id: 2002-override-conforms-to-the-first-superclass-only
      *> rules: [2002-SR-11.2.2-7]
      *> flag: {kind: syntax, at: [2002]}
      *> control: 2002-SR-11_2_2-7
      *> source-format: fixed
      *>---
      *> §2002:11.2.2 SR7: when a method-name is inherited from more
      *> than one class and the prototypes conflict, "a method with the
      *> same method-name shall be declared in this class. This method
      *> shall satisfy 11.6, METHOD-ID paragraph, syntax rule 9". M28HB
      *> returns an object of M28HX and M28HC one of M28HY, which are
      *> unrelated. The method M of M28HA returns an object of M28HX:
      *> it conforms to the method of M28HB and not to that of M28HC.
      *> Fails if the overriding method is compared with that of the
      *> first superclass only, or with none.
       IDENTIFICATION DIVISION.
       CLASS-ID. M28HX INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SAYX.
       PROCEDURE DIVISION.
           DISPLAY "SAYX".
       END METHOD SAYX.
       END OBJECT.
       END CLASS M28HX.
       IDENTIFICATION DIVISION.
       CLASS-ID. M28HY INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SAYY.
       PROCEDURE DIVISION.
           DISPLAY "SAYY".
       END METHOD SAYY.
       END OBJECT.
       END CLASS M28HY.
       IDENTIFICATION DIVISION.
       CLASS-ID. M28HB INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS M28HX.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE M28HX.
       PROCEDURE DIVISION RETURNING R.
           INVOKE M28HX "NEW" RETURNING R.
       END METHOD M.
       END OBJECT.
       END CLASS M28HB.
       IDENTIFICATION DIVISION.
       CLASS-ID. M28HC INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS M28HY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE M28HY.
       PROCEDURE DIVISION RETURNING R.
           INVOKE M28HY "NEW" RETURNING R.
       END METHOD M.
       END OBJECT.
       END CLASS M28HC.
       IDENTIFICATION DIVISION.
       CLASS-ID. M28HA INHERITS M28HB M28HC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS M28HB
           CLASS M28HC
           CLASS M28HX.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
<<     METHOD-ID. M OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE M28HX.
       PROCEDURE DIVISION RETURNING R.
           INVOKE M28HX "NEW" RETURNING R.
       END METHOD M.
       END OBJECT.
       END CLASS M28HA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M28HM.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM M28HM.
