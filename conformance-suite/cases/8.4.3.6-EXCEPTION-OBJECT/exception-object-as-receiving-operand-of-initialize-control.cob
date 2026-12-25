      *>--- conformance-case
      *> id: exception-object-as-receiving-operand-of-initialize-control
      *> rules: [2002-SR-8.4.2.6.2-1, 2014-SR-8.4.2.6.2-1,
      *>    SR-8.4.3.6.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> exception-object-as-receiving-operand-of-initialize: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EOINIM-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EOINIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE EOINIC "NEW" RETURNING U
           INITIALIZE U
           IF U = NULL
               DISPLAY "NULL"
           ELSE
               DISPLAY "OBJECT"
           END-IF
           STOP RUN.
       END PROGRAM EOINIM-C.
       IDENTIFICATION DIVISION.
       CLASS-ID. EOINIC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS EOINIC.
