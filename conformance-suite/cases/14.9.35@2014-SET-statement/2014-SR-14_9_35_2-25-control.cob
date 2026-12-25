      *>--- conformance-case
      *> id: 2014-SR-14_9_35_2-25-control
      *> rules: [2014-SR-14.9.35.2-25, 2002-SR-14.8.35.2-24,
      *>    SR-14.9.39.3-25]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> Control of 2014-SR-14_9_35_2-25: a locale-name is specified in
      *> the TO phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR25UD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE ES IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
           SET LOCALE USER-DEFAULT TO ES
           DISPLAY "DONE"
           STOP RUN.
