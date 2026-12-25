      *>--- conformance-case
      *> id: multiply-giving-alphanumeric-control
      *> rules: [2002-SR-14.8.25.2-2, 2014-SR-14.9.25.2-2,
      *>    SR-14.9.26.3-2, 1985-SR-VI.6.20.3-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> multiply-giving-alphanumeric:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MPYG-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4).
       01 N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MULTIPLY 2 BY 3 GIVING N.
           DISPLAY "DONE".
           STOP RUN.
