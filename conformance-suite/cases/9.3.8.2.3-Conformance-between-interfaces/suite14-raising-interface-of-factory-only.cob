      *>--- conformance-case
      *> id: suite14-raising-interface-of-factory-only
      *> rules: [GR-9.3.8.2.3-9, 2014-GR-9.3.8.1.2-9,
      *>    2002-GR-9.3.7.1.2-9]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The numbered items
      *>    say what every method of the implementing interface shall
      *>    satisfy, a requirement on the source text"}
      *> control: suite14_raising_factory_of_class
      *> source-format: fixed
      *>---
      *> §2014:9.3.8.1.2 GR9: "the name of an interface implemented by
      *> the instance object of that class, if the RAISING phrase in
      *> interface-1 does not specify the FACTORY phrase"
      *> The method of the class raises an instance of a class whose
      *> factory object alone implements the interface.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. WFN13F9A.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
       END METHOD W.
       END INTERFACE WFN13F9A.
       IDENTIFICATION DIVISION.
       CLASS-ID. WFN13F9F INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE WFN13F9A.
       IDENTIFICATION DIVISION.
       FACTORY. IMPLEMENTS WFN13F9A.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
           DISPLAY "W".
       END METHOD W.
       END FACTORY.
       END CLASS WFN13F9F.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. WFN13F9I.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE WFN13F9A.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION RAISING WFN13F9A.
       END METHOD M1.
       END INTERFACE WFN13F9I.
       IDENTIFICATION DIVISION.
       CLASS-ID. WFN13F9K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE WFN13F9I
           CLASS WFN13F9F.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS WFN13F9I.
       PROCEDURE DIVISION.
<<     METHOD-ID. M1.
       PROCEDURE DIVISION RAISING WFN13F9F.
           DISPLAY "M1".
       END METHOD M1.
       END OBJECT.
       END CLASS WFN13F9K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WFN13F9.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS WFN13F9K
           INTERFACE WFN13F9I
           INTERFACE WFN13F9A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE WFN13F9K.
       01 R USAGE OBJECT REFERENCE WFN13F9I.
       01 S USAGE OBJECT REFERENCE WFN13F9I.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE WFN13F9K "NEW" RETURNING O
           SET R TO O
           SET S TO R
           INVOKE S "M1"
           STOP RUN.
       END PROGRAM WFN13F9.
