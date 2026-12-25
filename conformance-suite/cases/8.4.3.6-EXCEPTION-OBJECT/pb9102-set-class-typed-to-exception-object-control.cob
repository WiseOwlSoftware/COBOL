      *>--- conformance-case
      *> id: pb9102-set-class-typed-to-exception-object-control
      *> rules: [2002-SR-8.4.2.6.2-2, 2014-SR-8.4.2.6.2-2,
      *>    SR-8.4.3.6.3-2, 2002-SR-14.8.35.2-12,
      *>    2014-SR-14.9.35.2-12, SR-14.9.39.3-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> pb9102-set-class-typed-to-exception-object:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB9102AC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS PB9102AC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9102A-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB9102AC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  U USAGE OBJECT REFERENCE.
       01  V USAGE OBJECT REFERENCE.
       01  T USAGE OBJECT REFERENCE PB9102AC.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET U V TO EXCEPTION-OBJECT
           IF V = NULL
               DISPLAY "NONE YET"
           ELSE
               DISPLAY "SOME"
           END-IF
           STOP RUN.
       END PROGRAM PB9102A-C.
