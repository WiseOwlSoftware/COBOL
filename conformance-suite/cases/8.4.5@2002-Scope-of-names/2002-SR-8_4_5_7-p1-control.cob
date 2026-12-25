      *>--- conformance-case
      *> id: 2002-SR-8_4_5_7-p1-control
      *> rules: [2002-SR-8.4.5.7-p1, SR-8.4.6.8-p1, 2014-SR-8.4.5.7-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2002-SR-8_4_5_7-p1:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP-C IS PROTOTYPE.
       PROCEDURE DIVISION.
       END PROGRAM SUBP-C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
             ENVIRONMENT DIVISION.
             CONFIGURATION SECTION.
             REPOSITORY.
                 PROGRAM SUBP-C.
       PROCEDURE DIVISION.
           CALL SUBP-C ON EXCEPTION DISPLAY "OK" END-CALL
           STOP RUN.
       END PROGRAM MAINP.
