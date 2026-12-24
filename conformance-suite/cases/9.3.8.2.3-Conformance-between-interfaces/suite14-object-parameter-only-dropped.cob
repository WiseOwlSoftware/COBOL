      *>--- conformance-case
      *> id: suite14-object-parameter-only-dropped
      *> rules: [GR-9.3.8.2.3-2, 2014-GR-9.3.8.1.2-2,
      *>    2002-GR-9.3.7.1.2-2]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The numbered items
      *>    say what every method of the implementing interface shall
      *>    satisfy, a requirement on the source text"}
      *> control: suite14_object_parameters_same_description
      *> source-format: fixed
      *>---
      *> §2014:9.3.8.1.2 GR2c: "the presence or absence of the FACTORY
      *> and ONLY phrases is the same in both interfaces."
      *> Only the interface writes ONLY.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. W1C3ETUJA.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
       END METHOD W.
       END INTERFACE W1C3ETUJA.
       IDENTIFICATION DIVISION.
       CLASS-ID. W1C3ETUJX INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE W1C3ETUJA.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS W1C3ETUJA.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
           DISPLAY "W".
       END METHOD W.
       END OBJECT.
       END CLASS W1C3ETUJX.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. W1C3ETUJI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W1C3ETUJX.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 USAGE OBJECT REFERENCE W1C3ETUJX ONLY.
       PROCEDURE DIVISION USING L1.
       END METHOD M1.
       END INTERFACE W1C3ETUJI.
       IDENTIFICATION DIVISION.
       CLASS-ID. W1C3ETUJK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE W1C3ETUJI
           CLASS W1C3ETUJX.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS W1C3ETUJI.
       PROCEDURE DIVISION.
<<     METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 USAGE OBJECT REFERENCE W1C3ETUJX.
       PROCEDURE DIVISION USING L1.
           DISPLAY "M1".
       END METHOD M1.
       END OBJECT.
       END CLASS W1C3ETUJK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1C3ETUJ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W1C3ETUJK
           INTERFACE W1C3ETUJI
           CLASS W1C3ETUJX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE W1C3ETUJK.
       01 R USAGE OBJECT REFERENCE W1C3ETUJI.
       01 S USAGE OBJECT REFERENCE W1C3ETUJI.
       01 V1 USAGE OBJECT REFERENCE W1C3ETUJX ONLY.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE W1C3ETUJK "NEW" RETURNING O
           SET R TO O
           SET S TO R
           INVOKE S "M1" USING V1
           STOP RUN.
       END PROGRAM W1C3ETUJ.
