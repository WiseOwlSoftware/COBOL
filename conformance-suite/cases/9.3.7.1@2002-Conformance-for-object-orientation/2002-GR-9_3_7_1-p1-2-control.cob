      *>--- conformance-case
      *> id: 2002-GR-9_3_7_1-p1-2-control
      *> rules: [2002-GR-9.3.7.1-p1, 2014-GR-9.3.8.1-p1,
      *>    GR-9.3.8.2.1-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2002-GR-9_3_7_1-p1-2: the same program without
      *> the violation.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IFCK.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE IFCK.
       IDENTIFICATION DIVISION.
       CLASS-ID. CLSK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE IFCK.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS IFCK.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
           DISPLAY "PING".
       END METHOD PING.
       END OBJECT.
       END CLASS CLSK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CLSK
           INTERFACE IFCK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OC USAGE OBJECT REFERENCE CLSK.
       01 OI USAGE OBJECT REFERENCE IFCK.
       PROCEDURE DIVISION.
           INVOKE CLSK "NEW" RETURNING OC
           SET OI TO OC
           STOP RUN.
       END PROGRAM MAINPK.
