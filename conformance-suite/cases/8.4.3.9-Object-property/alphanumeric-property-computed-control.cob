      *>--- conformance-case
      *> id: alphanumeric-property-computed-control
      *> rules: [2002-SR-8.4.2.9.2-6, 2014-SR-8.4.2.9.2-6,
      *>    SR-8.4.3.9.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of alphanumeric-property-computed: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRRCVM-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PRRCVC
           PROPERTY NM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PRRCVC.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE PRRCVC "NEW" RETURNING O
           MOVE "ABC" TO NM OF O
           DISPLAY "STORED"
           STOP RUN.
       END PROGRAM PRRCVM-C.
       IDENTIFICATION DIVISION.
       CLASS-ID. PRRCVC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SET PROPERTY NM.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-V PIC X(3).
       PROCEDURE DIVISION USING LK-V.
           DISPLAY "SET " LK-V.
       END METHOD.
       END OBJECT.
       END CLASS PRRCVC.
