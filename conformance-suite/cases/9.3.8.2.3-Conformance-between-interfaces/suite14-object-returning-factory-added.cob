      *>--- conformance-case
      *> id: suite14-object-returning-factory-added
      *> rules: [GR-9.3.8.2.3-5, 2014-GR-9.3.8.1.2-5,
      *>    2002-GR-9.3.7.1.2-5]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The numbered items
      *>    say what every method of the implementing interface shall
      *>    satisfy, a requirement on the source text"}
      *> control: suite14_object_returning_covariant
      *> source-format: fixed
      *>---
      *> §2014:9.3.8.1.2 GR5c3: "The presence or absence of the FACTORY
      *> phrase shall be the same."
      *> Only the class writes FACTORY.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. W141PSLPA.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
       END METHOD W.
       END INTERFACE W141PSLPA.
       IDENTIFICATION DIVISION.
       CLASS-ID. W141PSLPX INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE W141PSLPA.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS W141PSLPA.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
           DISPLAY "W".
       END METHOD W.
       END OBJECT.
       END CLASS W141PSLPX.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. W141PSLPI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W141PSLPX.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 USAGE OBJECT REFERENCE W141PSLPX.
       PROCEDURE DIVISION RETURNING L1.
       END METHOD M1.
       END INTERFACE W141PSLPI.
       IDENTIFICATION DIVISION.
       CLASS-ID. W141PSLPK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE W141PSLPI
           CLASS W141PSLPX.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS W141PSLPI.
       PROCEDURE DIVISION.
<<     METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 USAGE OBJECT REFERENCE FACTORY OF W141PSLPX.
       PROCEDURE DIVISION RETURNING L1.
           DISPLAY "M1"
           SET L1 TO NULL.
       END METHOD M1.
       END OBJECT.
       END CLASS W141PSLPK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W141PSLP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W141PSLPK
           INTERFACE W141PSLPI
           CLASS W141PSLPX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE W141PSLPK.
       01 R USAGE OBJECT REFERENCE W141PSLPI.
       01 S USAGE OBJECT REFERENCE W141PSLPI.
       01 V1 USAGE OBJECT REFERENCE W141PSLPX.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE W141PSLPK "NEW" RETURNING O
           SET R TO O
           SET S TO R
           INVOKE S "M1" RETURNING V1
           STOP RUN.
       END PROGRAM W141PSLP.
