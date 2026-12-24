      *>--- conformance-case
      *> id: pb9102_exception_object_viewed
      *> rules: [2002-SR-8.4.2.6.2-2, 2014-SR-8.4.2.6.2-2,
      *>    SR-8.4.3.6.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB9102. The control of the pb9102 refusals:
      *> EXCEPTION-OBJECT AS PB9102EC is an object-view, treated at
      *> compile time as described with the class-name
      *> (§2014:8.4.2.5.3 GR1), so it may be sent to a reference of
      *> that class; the universal U takes EXCEPTION-OBJECT itself
      *> (§2014:14.9.35.2 SR8). Before any object is raised both are
      *> NULL; in the declarative T and U reference the object that
      *> the RAISE names (§2014:8.4.2.6.3 GR1).
       IDENTIFICATION DIVISION.
       CLASS-ID. PB9102EC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS PB9102EC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9102E.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB9102EC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE PB9102EC.
       01  U USAGE OBJECT REFERENCE.
       01  T USAGE OBJECT REFERENCE PB9102EC.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SECT SECTION.
           USE AFTER EXCEPTION OBJECT PB9102EC.
       D-PARA.
           SET T TO EXCEPTION-OBJECT AS PB9102EC
           SET U TO EXCEPTION-OBJECT
           IF T = O DISPLAY "TYPED SAME" ELSE DISPLAY "TYPED DIFF".
           IF U = O DISPLAY "UNIV SAME" ELSE DISPLAY "UNIV DIFF".
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           INVOKE PB9102EC "NEW" RETURNING O
           SET U TO EXCEPTION-OBJECT
           IF U = NULL DISPLAY "NONE YET" ELSE DISPLAY "SOME".
           RAISE O
           DISPLAY "AFTER"
           STOP RUN.
       END PROGRAM PB9102E.
