      *>--- conformance-case
      *> id: exit-raising-superclass-of-the-raising-class
      *> rules: [2002-SR-14.8.13.2-5, 2014-SR-14.9.13.2-5,
      *>    SR-14.9.14.3-5, 2014-SR-14.9.17.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: exit-raising-superclass-of-the-raising-class-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.14.3 SR5 a) (§2014:14.9.13.2 SR5, §2002:14.8.13.2
      *> SR5):
      *> the class of identifier-1 "or one of the superclasses of that
      *> class is specified in the RAISING phrase of the procedure
      *> division header". O is of the class EXSUPA; the header names EXSUPB,
      *> a subclass of it. The control raises an object of EXSUPB. Fails
      *> if two classes related in either direction are accepted.
       IDENTIFICATION DIVISION.
       CLASS-ID. EXSUPA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS EXSUPA.
       IDENTIFICATION DIVISION.
       CLASS-ID. EXSUPB INHERITS FROM EXSUPA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXSUPA.
       END CLASS EXSUPB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXSUPM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXSUPA
           CLASS EXSUPB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "N".
       01 O USAGE OBJECT REFERENCE EXSUPA.
       01 P USAGE OBJECT REFERENCE EXSUPB.
       PROCEDURE DIVISION RAISING EXSUPB.
       MAIN-P.
           IF W = "Y"
               EXIT PROGRAM
                   RAISING
<<                 O
           END-IF.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM EXSUPM.
