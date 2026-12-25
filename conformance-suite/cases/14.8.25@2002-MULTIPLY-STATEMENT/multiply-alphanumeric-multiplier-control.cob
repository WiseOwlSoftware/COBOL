      *>--- conformance-case
      *> id: multiply-alphanumeric-multiplier-control
      *> rules: [2002-SR-14.8.25.2-1, 2014-SR-14.9.25.2-1,
      *>    SR-14.9.26.3-1, 1985-SR-VI.6.20.3-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> multiply-alphanumeric-multiplier:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MPYA-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "2".
       01 N PIC 9 VALUE 2.
       01 M PIC 99 VALUE 3.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MULTIPLY N BY M.
           DISPLAY "DONE".
           STOP RUN.
