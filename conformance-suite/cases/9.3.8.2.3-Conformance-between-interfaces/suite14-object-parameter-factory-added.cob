      *>--- conformance-case
      *> id: suite14-object-parameter-factory-added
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
      *> Only the class writes FACTORY.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. W1Y40542A.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
       END METHOD W.
       END INTERFACE W1Y40542A.
       IDENTIFICATION DIVISION.
       CLASS-ID. W1Y40542X INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE W1Y40542A.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS W1Y40542A.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
           DISPLAY "W".
       END METHOD W.
       END OBJECT.
       END CLASS W1Y40542X.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. W1Y40542I.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W1Y40542X.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 USAGE OBJECT REFERENCE W1Y40542X.
       PROCEDURE DIVISION USING L1.
       END METHOD M1.
       END INTERFACE W1Y40542I.
       IDENTIFICATION DIVISION.
       CLASS-ID. W1Y40542K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE W1Y40542I
           CLASS W1Y40542X.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS W1Y40542I.
       PROCEDURE DIVISION.
<<     METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 USAGE OBJECT REFERENCE FACTORY OF W1Y40542X.
       PROCEDURE DIVISION USING L1.
           DISPLAY "M1".
       END METHOD M1.
       END OBJECT.
       END CLASS W1Y40542K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1Y40542.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W1Y40542K
           INTERFACE W1Y40542I
           CLASS W1Y40542X.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE W1Y40542K.
       01 R USAGE OBJECT REFERENCE W1Y40542I.
       01 S USAGE OBJECT REFERENCE W1Y40542I.
       01 V1 USAGE OBJECT REFERENCE W1Y40542X.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE W1Y40542K "NEW" RETURNING O
           SET R TO O
           SET S TO R
           INVOKE S "M1" USING V1
           STOP RUN.
       END PROGRAM W1Y40542.
