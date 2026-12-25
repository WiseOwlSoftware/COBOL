      *>--- conformance-case
      *> id: 2002-GR-9_3_7_1-p1-2
      *> rules: [2002-GR-9.3.7.1-p1, 2014-GR-9.3.8.1-p1,
      *>    GR-9.3.8.2.1-p1, 2002-SR-14.8.35.2-12,
      *>    2014-SR-14.9.35.2-12]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the SET statement
      *>    uses the relation in the direction it does not have,
      *>    visible in its operands"}
      *> control: 2002-GR-9_3_7_1-p1-2-control
      *> source-format: fixed
      *>---
      *> §2002:9.3.7.1 p1: conformance is one-way. Object class CLS
      *> conforms to interface IFC, so SET OI TO OC is legal; IFC
      *> does not conform to CLS, so SET OC TO OI is not
      *> (§2002:14.8.35.2).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IFC.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE IFC.
       IDENTIFICATION DIVISION.
       CLASS-ID. CLS INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE IFC.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS IFC.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
           DISPLAY "PING".
       END METHOD PING.
       END OBJECT.
       END CLASS CLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CLS
           INTERFACE IFC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OC USAGE OBJECT REFERENCE CLS.
       01 OI USAGE OBJECT REFERENCE IFC.
       PROCEDURE DIVISION.
           INVOKE CLS "NEW" RETURNING OC
           SET OI TO OC
<<         SET OC TO OI
           STOP RUN.
       END PROGRAM MAINP.
