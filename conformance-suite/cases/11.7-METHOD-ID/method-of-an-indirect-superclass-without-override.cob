      *>--- conformance-case
      *> id: method-of-an-indirect-superclass-without-override
      *> rules: [SR-11.7.3-4, 2014-SR-11.7.2-4, 2002-SR-11.6.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control:
      *>    method-of-an-indirect-superclass-without-override-control
      *> source-format: fixed
      *>---
      *> §2002:11.6.2 SR4a: "if this method definition is contained in
      *> a class definition, no inherited method shall have the same
      *> name as the method declared by this method definition"; from
      *> 2014 (§2014:11.7.2 SR4a, §2023:11.7.3 SR4a) "the same method
      *> resolution signature", which the two methods without
      *> parameters have. M28IC inherits M from M28IA through M28IB,
      *> which declares no M. Fails if only the methods the direct
      *> superclass declares are looked at.
       IDENTIFICATION DIVISION.
       CLASS-ID. M28IA INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION.
           DISPLAY "FIRST".
       END METHOD M.
       END OBJECT.
       END CLASS M28IA.
       IDENTIFICATION DIVISION.
       CLASS-ID. M28IB INHERITS M28IA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS M28IA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
           DISPLAY "SECOND".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS M28IB.
       IDENTIFICATION DIVISION.
       CLASS-ID. M28IC INHERITS M28IB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS M28IB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
<<     METHOD-ID. M.
       PROCEDURE DIVISION.
           DISPLAY "THIRD".
       END METHOD M.
       END OBJECT.
       END CLASS M28IC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M28IM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS M28IC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE M28IC.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE M28IC "NEW" RETURNING O
           INVOKE O "M"
           STOP RUN.
       END PROGRAM M28IM.
