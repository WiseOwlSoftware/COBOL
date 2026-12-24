      *>--- conformance-case
      *> id: suite14-object-returning-factory-dropped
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
      *> Only the interface writes FACTORY.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. WGYBZNAA.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
       END METHOD W.
       END INTERFACE WGYBZNAA.
       IDENTIFICATION DIVISION.
       CLASS-ID. WGYBZNAX INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE WGYBZNAA.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS WGYBZNAA.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
           DISPLAY "W".
       END METHOD W.
       END OBJECT.
       END CLASS WGYBZNAX.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. WGYBZNAI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS WGYBZNAX.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 USAGE OBJECT REFERENCE FACTORY OF WGYBZNAX.
       PROCEDURE DIVISION RETURNING L1.
       END METHOD M1.
       END INTERFACE WGYBZNAI.
       IDENTIFICATION DIVISION.
       CLASS-ID. WGYBZNAK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE WGYBZNAI
           CLASS WGYBZNAX.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS WGYBZNAI.
       PROCEDURE DIVISION.
<<     METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 USAGE OBJECT REFERENCE WGYBZNAX.
       PROCEDURE DIVISION RETURNING L1.
           DISPLAY "M1"
           SET L1 TO NULL.
       END METHOD M1.
       END OBJECT.
       END CLASS WGYBZNAK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WGYBZNA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS WGYBZNAK
           INTERFACE WGYBZNAI
           CLASS WGYBZNAX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE WGYBZNAK.
       01 R USAGE OBJECT REFERENCE WGYBZNAI.
       01 S USAGE OBJECT REFERENCE WGYBZNAI.
       01 V1 USAGE OBJECT REFERENCE FACTORY OF WGYBZNAX.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE WGYBZNAK "NEW" RETURNING O
           SET R TO O
           SET S TO R
           INVOKE S "M1" RETURNING V1
           STOP RUN.
       END PROGRAM WGYBZNA.
