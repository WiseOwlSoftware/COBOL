      *>--- conformance-case
      *> id: repository-second-intrinsic-name-as-data-name-control
      *> rules: [SR-12.3.8.3-12, 2014-SR-12.3.7.2-12,
      *>    2002-SR-12.2.7.2-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of repository-second-intrinsic-name-as-data-name:
      *> the item has a name that is no function.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RISNAMK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION MAX MIN INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MIN-1 PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
