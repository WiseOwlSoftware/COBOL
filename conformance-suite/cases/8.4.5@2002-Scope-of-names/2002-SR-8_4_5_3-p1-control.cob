      *>--- conformance-case
      *> id: 2002-SR-8_4_5_3-p1-control
      *> rules: [2002-SR-8.4.5.3-p1, SR-8.4.6.4-p1, GR-8.3.2.2.17-p1,
      *>    2014-SR-8.4.5.3-p1, SR-8.4.6.4-p5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2002-SR-8_4_5_3-p1:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       CLASS-ID. FOO.
       END CLASS FOO.
       IDENTIFICATION DIVISION.
       CLASS-ID. BAR.
       END CLASS BAR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS FOO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X USAGE OBJECT REFERENCE FOO.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM MAIN.
