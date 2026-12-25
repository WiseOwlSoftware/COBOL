      *>--- conformance-case
      *> id: function-name-of-a-function-specifier-as-data-name-control
      *> rules: [2002-SR-8.3.1.1-5, 2014-SR-8.3.1.1-5, SR-8.3.2.1-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> function-name-of-a-function-specifier-as-data-name: the
      *> function-specifier names MIN, so MAX may be a data-name
      *> (§2002:8.3.1.1 SR5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR5SPECC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION MIN INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 MAX PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
