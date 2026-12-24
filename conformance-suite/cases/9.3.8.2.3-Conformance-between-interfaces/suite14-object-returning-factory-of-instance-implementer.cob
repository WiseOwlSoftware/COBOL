      *>--- conformance-case
      *> id: suite14-object-returning-factory-of-instance-implementer
      *> rules: [GR-9.3.8.2.3-5, 2014-GR-9.3.8.1.2-5,
      *>    2002-GR-9.3.7.1.2-5]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The numbered items
      *>    say what every method of the implementing interface shall
      *>    satisfy, a requirement on the source text"}
      *> control: suite14_object_returning_covariant
      *> source-format: fixed
      *>---
      *> §2014:9.3.8.1.2 GR5b: "the factory object of the specified
      *> class shall be described with an IMPLEMENTS clause that
      *> references int-r"
      *> FACTORY is written, and only the instance objects of the class
      *> implement the interface.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. W1QABG33A.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
       END METHOD W.
       END INTERFACE W1QABG33A.
       IDENTIFICATION DIVISION.
       CLASS-ID. W1QABG33X INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE W1QABG33A.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS W1QABG33A.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
           DISPLAY "W".
       END METHOD W.
       END OBJECT.
       END CLASS W1QABG33X.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. W1QABG33I.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE W1QABG33A.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 USAGE OBJECT REFERENCE W1QABG33A.
       PROCEDURE DIVISION RETURNING L1.
       END METHOD M1.
       END INTERFACE W1QABG33I.
       IDENTIFICATION DIVISION.
       CLASS-ID. W1QABG33K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE W1QABG33I
           CLASS W1QABG33X.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS W1QABG33I.
       PROCEDURE DIVISION.
<<     METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 USAGE OBJECT REFERENCE FACTORY OF W1QABG33X.
       PROCEDURE DIVISION RETURNING L1.
           DISPLAY "M1"
           SET L1 TO NULL.
       END METHOD M1.
       END OBJECT.
       END CLASS W1QABG33K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1QABG33.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W1QABG33K
           INTERFACE W1QABG33I
           INTERFACE W1QABG33A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE W1QABG33K.
       01 R USAGE OBJECT REFERENCE W1QABG33I.
       01 S USAGE OBJECT REFERENCE W1QABG33I.
       01 V1 USAGE OBJECT REFERENCE W1QABG33A.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE W1QABG33K "NEW" RETURNING O
           SET R TO O
           SET S TO R
           INVOKE S "M1" RETURNING V1
           STOP RUN.
       END PROGRAM W1QABG33.
