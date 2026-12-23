      *>--- conformance-case
      *> id: 2002-GR-9_3_7_1-p1-3
      *> rules: [2002-GR-9.3.7.1-p1, 2014-GR-9.3.8.1-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.3.7.1 p1, the legal side: an object of class CLS is
      *> used through interface IFC, which its object interface
      *> conforms to.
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
           INVOKE OI "PING"
           STOP RUN.
       END PROGRAM MAINP.
