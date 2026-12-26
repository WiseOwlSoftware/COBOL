      *>--- conformance-case
      *> id: exit-raising-superclass-of-the-raising-class-control
      *> rules: [2002-SR-14.8.13.2-5, 2014-SR-14.9.13.2-5,
      *>    SR-14.9.14.3-5, 2014-SR-14.9.17.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> exit-raising-superclass-of-the-raising-class:
      *> the same program without the violation. The marked line holds
      *> the operand alone, as there.
       IDENTIFICATION DIVISION.
       CLASS-ID. EXSUKA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS EXSUKA.
       IDENTIFICATION DIVISION.
       CLASS-ID. EXSUKB INHERITS FROM EXSUKA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXSUKA.
       END CLASS EXSUKB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXSUKM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXSUKA
           CLASS EXSUKB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "N".
       01 O USAGE OBJECT REFERENCE EXSUKA.
       01 P USAGE OBJECT REFERENCE EXSUKB.
       PROCEDURE DIVISION RAISING EXSUKB.
       MAIN-P.
           IF W = "Y"
               EXIT PROGRAM
                   RAISING
<<                 P
           END-IF.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM EXSUKM.
