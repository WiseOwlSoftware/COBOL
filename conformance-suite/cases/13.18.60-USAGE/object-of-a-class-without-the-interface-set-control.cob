      *>--- conformance-case
      *> id: object-of-a-class-without-the-interface-set-control
      *> rules: [GR-13.18.60.4-22, 2014-GR-13.18.60.3-21,
      *>    2002-GR-13.16.58.3-14]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of object-of-a-class-without-the-interface-set:
      *> the class implements the interface, so the SET statement is
      *> legal and the object is reached through the reference.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. REFIFYI.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE REFIFYI.
       IDENTIFICATION DIVISION.
       CLASS-ID. REFIFYC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE REFIFYI.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS REFIFYI.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       PING-P.
           DISPLAY "PING".
       END METHOD PING.
       END OBJECT.
       END CLASS REFIFYC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REFIFYM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS REFIFYC
           INTERFACE REFIFYI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OC USAGE OBJECT REFERENCE REFIFYC.
       01  OI USAGE OBJECT REFERENCE REFIFYI.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE REFIFYC "NEW" RETURNING OC.
           SET OI TO OC.
           INVOKE OI "PING".
           STOP RUN.
       END PROGRAM REFIFYM.
