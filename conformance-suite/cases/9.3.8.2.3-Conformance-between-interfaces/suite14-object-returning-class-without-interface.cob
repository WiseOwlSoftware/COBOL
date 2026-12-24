      *>--- conformance-case
      *> id: suite14-object-returning-class-without-interface
      *> rules: [GR-9.3.8.2.3-5, 2014-GR-9.3.8.1.2-5,
      *>    2002-GR-9.3.7.1.2-5]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The numbered items
      *>    say what every method of the implementing interface shall
      *>    satisfy, a requirement on the source text"}
      *> control: suite14_object_returning_covariant
      *> source-format: fixed
      *>---
      *> §2014:9.3.8.1.2 GR5b: "the instance objects of the specified
      *> class shall be described with an IMPLEMENTS clause that
      *> references int-r"
      *> The class returns a class that does not implement the
      *> interface.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. W1LVAHR9A.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
       END METHOD W.
       END INTERFACE W1LVAHR9A.
       IDENTIFICATION DIVISION.
       CLASS-ID. W1LVAHR9Z INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS W1LVAHR9Z.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. W1LVAHR9I.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE W1LVAHR9A.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 USAGE OBJECT REFERENCE W1LVAHR9A.
       PROCEDURE DIVISION RETURNING L1.
       END METHOD M1.
       END INTERFACE W1LVAHR9I.
       IDENTIFICATION DIVISION.
       CLASS-ID. W1LVAHR9K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE W1LVAHR9I
           CLASS W1LVAHR9Z.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS W1LVAHR9I.
       PROCEDURE DIVISION.
<<     METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 USAGE OBJECT REFERENCE W1LVAHR9Z.
       PROCEDURE DIVISION RETURNING L1.
           DISPLAY "M1"
           SET L1 TO NULL.
       END METHOD M1.
       END OBJECT.
       END CLASS W1LVAHR9K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1LVAHR9.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W1LVAHR9K
           INTERFACE W1LVAHR9I
           INTERFACE W1LVAHR9A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE W1LVAHR9K.
       01 R USAGE OBJECT REFERENCE W1LVAHR9I.
       01 S USAGE OBJECT REFERENCE W1LVAHR9I.
       01 V1 USAGE OBJECT REFERENCE W1LVAHR9A.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE W1LVAHR9K "NEW" RETURNING O
           SET R TO O
           SET S TO R
           INVOKE S "M1" RETURNING V1
           STOP RUN.
       END PROGRAM W1LVAHR9.
