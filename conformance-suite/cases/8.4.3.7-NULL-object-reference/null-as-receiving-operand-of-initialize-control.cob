      *>--- conformance-case
      *> id: null-as-receiving-operand-of-initialize-control
      *> rules: [2002-SR-8.4.2.7.2-1, 2014-SR-8.4.2.7.2-1,
      *>    SR-8.4.3.7.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of null-as-receiving-operand-of-initialize: the
      *> same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NLINIM-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS NLINIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       01 V USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE NLINIC "NEW" RETURNING U
           SET V TO NULL
           INITIALIZE U
               REPLACING OBJECT-REFERENCE DATA BY V
           IF U = NULL
               DISPLAY "NULL"
           ELSE
               DISPLAY "OBJECT"
           END-IF
           STOP RUN.
       END PROGRAM NLINIM-C.
       IDENTIFICATION DIVISION.
       CLASS-ID. NLINIC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS NLINIC.
