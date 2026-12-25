      *>--- conformance-case
      *> id: multiply-by-alphanumeric-item-giving-control
      *> rules: [2002-SR-14.8.25.2-1, 2014-SR-14.9.25.2-1,
      *>    SR-14.9.26.3-1, 1985-SR-VI.6.20.3-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> multiply-by-alphanumeric-item-giving:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MPYB-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "3".
       01 M PIC 9 VALUE 3.
       01 N PIC 99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MULTIPLY 2 BY M GIVING N.
           DISPLAY "DONE".
           STOP RUN.
