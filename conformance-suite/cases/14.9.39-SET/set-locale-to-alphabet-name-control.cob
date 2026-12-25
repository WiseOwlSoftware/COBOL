      *>--- conformance-case
      *> id: set-locale-to-alphabet-name-control
      *> rules: [SR-14.9.39.3-26, 2014-SR-14.9.35.2-26,
      *>    2002-SR-14.8.35.2-25]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> requires: [A.4.9]
      *>---
      *> Control of set-locale-to-alphabet-name: a LOCALE clause
      *> specifies the name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETLAN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE NAME-1 IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           IF W = 2
               SET LOCALE LC_ALL TO NAME-1
           END-IF
           DISPLAY "DONE".
           STOP RUN.
