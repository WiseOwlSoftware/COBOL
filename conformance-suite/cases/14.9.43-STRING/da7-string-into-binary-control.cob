      *>--- conformance-case
      *> id: da7-string-into-binary-control
      *> rules: [SR-14.9.43.3-1, 2002-SR-14.8.39.2-1,
      *>    2014-SR-14.9.39.2-1, 1985-SR-VI.6.25.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of da7-string-into-binary: identifier-3 is of usage
      *> display.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGDA7STRINGINTOBIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C PIC X(5).
       01 X PIC X(5) VALUE "abcde".
       PROCEDURE DIVISION.
       MAIN.
           STRING X DELIMITED BY SIZE INTO C.
           DISPLAY "DONE".
           STOP RUN.
