      *>--- conformance-case
      *> id: suite14_implemented_method_without_override
      *> rules: [SR-11.7.3-3, 2014-SR-11.7.2-3, 2002-SR-11.6.2-3,
      *>    2002-SR-8.10-T1.22, SR-8.10-T2.11]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:11.7.2 SR3: "there shall be a method with the same method
      *> resolution signature as the method declared by this method
      *> definition defined in a superclass"
      *> A method of an implemented interface is defined without
      *> OVERRIDE. The control of the case that writes the phrase.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. W9TBZNWA.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
       END METHOD W.
       END INTERFACE W9TBZNWA.
       IDENTIFICATION DIVISION.
       CLASS-ID. W9TBZNWK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE W9TBZNWA.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS W9TBZNWA.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
           DISPLAY "W".
       END METHOD W.
       END OBJECT.
       END CLASS W9TBZNWK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W9TBZNW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W9TBZNWK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE W9TBZNWK.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE W9TBZNWK "NEW" RETURNING O
           INVOKE O "W"
           STOP RUN.
       END PROGRAM W9TBZNW.
