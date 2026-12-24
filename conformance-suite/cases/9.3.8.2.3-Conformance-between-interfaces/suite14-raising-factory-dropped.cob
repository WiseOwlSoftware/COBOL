      *>--- conformance-case
      *> id: suite14-raising-factory-dropped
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
      *> The method of the class raises the factory object; the
      *> interface names the class without FACTORY.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. WN53NEAA.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
       END METHOD W.
       END INTERFACE WN53NEAA.
       IDENTIFICATION DIVISION.
       CLASS-ID. WN53NEAX INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE WN53NEAA.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS WN53NEAA.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
           DISPLAY "W".
       END METHOD W.
       END OBJECT.
       END CLASS WN53NEAX.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. WN53NEAI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS WN53NEAX.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION RAISING WN53NEAX.
       END METHOD M1.
       END INTERFACE WN53NEAI.
       IDENTIFICATION DIVISION.
       CLASS-ID. WN53NEAK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE WN53NEAI
           CLASS WN53NEAX.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS WN53NEAI.
       PROCEDURE DIVISION.
<<     METHOD-ID. M1.
       PROCEDURE DIVISION RAISING FACTORY OF WN53NEAX.
           DISPLAY "M1".
       END METHOD M1.
       END OBJECT.
       END CLASS WN53NEAK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WN53NEA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS WN53NEAK
           INTERFACE WN53NEAI
           CLASS WN53NEAX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE WN53NEAK.
       01 R USAGE OBJECT REFERENCE WN53NEAI.
       01 S USAGE OBJECT REFERENCE WN53NEAI.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE WN53NEAK "NEW" RETURNING O
           SET R TO O
           SET S TO R
           INVOKE S "M1"
           STOP RUN.
       END PROGRAM WN53NEA.
