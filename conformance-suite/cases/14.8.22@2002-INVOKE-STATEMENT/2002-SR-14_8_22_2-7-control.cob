      *>--- conformance-case
      *> id: 2002-SR-14_8_22_2-7-control
      *> rules: [2002-SR-14.8.22.2-7, 2014-SR-14.9.22.2-7,
      *>    SR-14.9.23.3-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2002-SR-14_8_22_2-7:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE BASE.
       01 UOBJ USAGE OBJECT REFERENCE.
       01 MNAME PIC X(30) VALUE "FactoryObject".
       PROCEDURE DIVISION.
           IF UOBJ NOT = NULL INVOKE UOBJ MNAME END-IF.
           DISPLAY "OK"
           STOP RUN.
