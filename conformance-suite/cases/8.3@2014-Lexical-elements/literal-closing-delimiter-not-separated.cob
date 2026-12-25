      *>--- conformance-case
      *> id: literal-closing-delimiter-not-separated
      *> rules: [2002-SR-8.3.2-5, 2014-SR-8.3.2-5, 1985-SR-IV.4.2.1-5,
      *>    SR-8.3.5-5]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: literal-closing-delimiter-not-separated-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLGLUE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC X VALUE "Z".
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         DISPLAY "AB"N.
           STOP RUN.
