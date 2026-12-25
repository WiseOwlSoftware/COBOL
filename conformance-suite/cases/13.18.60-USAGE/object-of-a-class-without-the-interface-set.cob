      *>--- conformance-case
      *> id: object-of-a-class-without-the-interface-set
      *> rules: [GR-13.18.60.4-22, 2014-GR-13.18.60.3-21,
      *>    2002-GR-13.16.58.3-14]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the SET statement
      *>    uses two references whose types the source text gives"}
      *> control: object-of-a-class-without-the-interface-set-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.4 GR22: an object reference described with an
      *> interface-name contains null or a reference to an object that
      *> implements the interface. The class REFIFNC does not implement
      *> REFIFNI, so the SET statement of the marked line is refused.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. REFIFNI.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE REFIFNI.
       IDENTIFICATION DIVISION.
       CLASS-ID. REFIFNC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE REFIFNI.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       PING-P.
           DISPLAY "PING".
       END METHOD PING.
       END OBJECT.
       END CLASS REFIFNC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REFIFNM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS REFIFNC
           INTERFACE REFIFNI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OC USAGE OBJECT REFERENCE REFIFNC.
       01  OI USAGE OBJECT REFERENCE REFIFNI.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE REFIFNC "NEW" RETURNING OC.
<<         SET OI TO OC.
           INVOKE OI "PING".
           STOP RUN.
       END PROGRAM REFIFNM.
