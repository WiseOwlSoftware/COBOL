      *>--- conformance-case
      *> id: suite14-object-returning-instance-of-factory-implementer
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
      *> Only the factory object of the returned class implements the
      *> interface, and FACTORY is not written.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. WYRFFW5A.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
       END METHOD W.
       END INTERFACE WYRFFW5A.
       IDENTIFICATION DIVISION.
       CLASS-ID. WYRFFW5F INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE WYRFFW5A.
       IDENTIFICATION DIVISION.
       FACTORY. IMPLEMENTS WYRFFW5A.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
           DISPLAY "W".
       END METHOD W.
       END FACTORY.
       END CLASS WYRFFW5F.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. WYRFFW5I.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE WYRFFW5A.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 USAGE OBJECT REFERENCE WYRFFW5A.
       PROCEDURE DIVISION RETURNING L1.
       END METHOD M1.
       END INTERFACE WYRFFW5I.
       IDENTIFICATION DIVISION.
       CLASS-ID. WYRFFW5K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE WYRFFW5I
           CLASS WYRFFW5F.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS WYRFFW5I.
       PROCEDURE DIVISION.
<<     METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 USAGE OBJECT REFERENCE WYRFFW5F.
       PROCEDURE DIVISION RETURNING L1.
           DISPLAY "M1"
           SET L1 TO NULL.
       END METHOD M1.
       END OBJECT.
       END CLASS WYRFFW5K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WYRFFW5.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS WYRFFW5K
           INTERFACE WYRFFW5I
           INTERFACE WYRFFW5A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE WYRFFW5K.
       01 R USAGE OBJECT REFERENCE WYRFFW5I.
       01 S USAGE OBJECT REFERENCE WYRFFW5I.
       01 V1 USAGE OBJECT REFERENCE WYRFFW5A.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE WYRFFW5K "NEW" RETURNING O
           SET R TO O
           SET S TO R
           INVOKE S "M1" RETURNING V1
           STOP RUN.
       END PROGRAM WYRFFW5.
