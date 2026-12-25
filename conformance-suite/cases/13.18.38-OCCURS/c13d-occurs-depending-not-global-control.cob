      *>--- conformance-case
      *> id: c13d-occurs-depending-not-global-control
      *> rules: [SR-13.18.38.3-18, 2014-SR-13.18.38.2-18,
      *>    2002-SR-13.16.36.2-17, 1985-SR-VI.5.8.3-9, 2002-FMT-13.14.1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of c13d-occurs-depending-not-global: the same
      *> program with the violation removed. It compiles and prints
      *> its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D415C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  M PIC 9 VALUE 2 GLOBAL.
       01  R GLOBAL.
           05 T PIC X OCCURS 1 TO 3 DEPENDING ON M.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
