      *>--- conformance-case
      *> id: pb1425-object-view-receiving-control
      *> rules: [2002-SR-8.4.2.5.2-2, 2014-SR-8.4.2.5.2-2,
      *>    SR-8.4.3.5.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb1425-object-view-receiving: the same program
      *> with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1425W2-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1425W2C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE PB1425W2C "NEW" RETURNING U
           IF U = NULL
               DISPLAY "NULL"
           ELSE
               DISPLAY "OBJECT"
           END-IF
           STOP RUN.
       END PROGRAM PB1425W2-C.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1425W2C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS PB1425W2C.
