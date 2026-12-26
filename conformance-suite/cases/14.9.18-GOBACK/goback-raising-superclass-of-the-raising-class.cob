      *>--- conformance-case
      *> id: goback-raising-superclass-of-the-raising-class
      *> rules: [SR-14.9.18.3-4, 2014-SR-14.9.17.2-4]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: goback-raising-superclass-of-the-raising-class-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.18.3 SR4 a) (§2014:14.9.17.2 SR4):
      *> the class of identifier-1 "or one of the superclasses of that
      *> class is specified in the RAISING phrase of the procedure
      *> division header". O is of the class GBSUPA; the header names GBSUPB,
      *> a subclass of it. The control raises an object of GBSUPB. Fails
      *> if two classes related in either direction are accepted.
       IDENTIFICATION DIVISION.
       CLASS-ID. GBSUPA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS GBSUPA.
       IDENTIFICATION DIVISION.
       CLASS-ID. GBSUPB INHERITS FROM GBSUPA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GBSUPA.
       END CLASS GBSUPB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GBSUPM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GBSUPA
           CLASS GBSUPB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "N".
       01 O USAGE OBJECT REFERENCE GBSUPA.
       01 P USAGE OBJECT REFERENCE GBSUPB.
       PROCEDURE DIVISION RAISING GBSUPB.
       MAIN-P.
           IF W = "Y"
               GOBACK
                   RAISING
<<                 O
           END-IF.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM GBSUPM.
