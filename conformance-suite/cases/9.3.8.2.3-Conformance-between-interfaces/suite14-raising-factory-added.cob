      *>--- conformance-case
      *> id: suite14-raising-factory-added
      *> rules: [GR-9.3.8.2.3-9, 2014-GR-9.3.8.1.2-9,
      *>    2002-GR-9.3.7.1.2-9]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The numbered items
      *>    say what every method of the implementing interface shall
      *>    satisfy, a requirement on the source text"}
      *> control: suite14_raising_factory_of_class
      *> source-format: fixed
      *>---
      *> §2014:9.3.8.1.2 GR9: "including the FACTORY phrase if and only
      *> if the RAISING phrase in interface-1 specifies the FACTORY
      *> phrase"
      *> The method of the class raises an instance; the interface names
      *> the class with FACTORY.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. W1BKSYC2A.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
       END METHOD W.
       END INTERFACE W1BKSYC2A.
       IDENTIFICATION DIVISION.
       CLASS-ID. W1BKSYC2X INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE W1BKSYC2A.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS W1BKSYC2A.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
           DISPLAY "W".
       END METHOD W.
       END OBJECT.
       END CLASS W1BKSYC2X.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. W1BKSYC2I.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W1BKSYC2X.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION RAISING FACTORY OF W1BKSYC2X.
       END METHOD M1.
       END INTERFACE W1BKSYC2I.
       IDENTIFICATION DIVISION.
       CLASS-ID. W1BKSYC2K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE W1BKSYC2I
           CLASS W1BKSYC2X.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS W1BKSYC2I.
       PROCEDURE DIVISION.
<<     METHOD-ID. M1.
       PROCEDURE DIVISION RAISING W1BKSYC2X.
           DISPLAY "M1".
       END METHOD M1.
       END OBJECT.
       END CLASS W1BKSYC2K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1BKSYC2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W1BKSYC2K
           INTERFACE W1BKSYC2I
           CLASS W1BKSYC2X.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE W1BKSYC2K.
       01 R USAGE OBJECT REFERENCE W1BKSYC2I.
       01 S USAGE OBJECT REFERENCE W1BKSYC2I.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE W1BKSYC2K "NEW" RETURNING O
           SET R TO O
           SET S TO R
           INVOKE S "M1"
           STOP RUN.
       END PROGRAM W1BKSYC2.
