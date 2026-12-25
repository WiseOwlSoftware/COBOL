      *>--- conformance-case
      *> id: cancel-class-name-ok
      *> rules: [2002-SR-14.8.5.2-3, 2014-SR-14.9.5.2-3, SR-14.9.5.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of cancel-class-name: the same program with the
      *> violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. KCNAP IS PROTOTYPE.
       PROCEDURE DIVISION.
       END PROGRAM KCNAP.
       IDENTIFICATION DIVISION.
       CLASS-ID. KCNAC.
       END CLASS KCNAC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. KCNAM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS KCNAC
           PROGRAM KCNAP.
       PROCEDURE DIVISION.
       MAIN-P.
           CANCEL KCNAP
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM KCNAM.
