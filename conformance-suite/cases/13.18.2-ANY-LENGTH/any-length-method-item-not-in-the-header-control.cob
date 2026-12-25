      *>--- conformance-case
      *> id: any-length-method-item-not-in-the-header-control
      *> rules: [2002-SR-13.16.2.2-2, 2014-SR-13.18.2.2-3,
      *>    SR-13.18.2.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of any-length-method-item-not-in-the-header: the
      *> same program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALMNREFC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ALMNREFCK.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM ALMNREFC.
       IDENTIFICATION DIVISION.
       CLASS-ID. ALMNREFCK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01  K PIC X.
       01  L PIC X.
       PROCEDURE DIVISION USING K.
           DISPLAY K.
       END METHOD SHOW.
       END OBJECT.
       END CLASS ALMNREFCK.
