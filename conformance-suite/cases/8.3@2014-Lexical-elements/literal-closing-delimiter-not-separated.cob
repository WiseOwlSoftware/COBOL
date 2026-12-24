      *>--- conformance-case
      *> id: literal-closing-delimiter-not-separated
      *> rules: [2002-SR-8.3.2-5, 2014-SR-8.3.2-5]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: literal-closing-delimiter-not-separated-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLGLUE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3) VALUE 5.
       PROCEDURE DIVISION.
<<         DISPLAY "OK".
           STOP RUN.
