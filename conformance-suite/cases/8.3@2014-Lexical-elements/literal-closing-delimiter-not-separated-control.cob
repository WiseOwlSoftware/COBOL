      *>--- conformance-case
      *> id: literal-closing-delimiter-not-separated-control
      *> rules: [2002-SR-8.3.2-5, 2014-SR-8.3.2-5, 1985-SR-IV.4.2.1-5,
      *>    SR-8.3.5-5]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> literal-closing-delimiter-not-separated:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLGLUE-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC X VALUE "Z".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "AB" N.
           STOP RUN.
