      *>--- conformance-case
      *> id: c13d-occurs-depending-not-external-control
      *> rules: [SR-13.18.38.3-21, 2014-SR-13.18.38.2-21,
      *>     2002-SR-13.16.36.2-19, 1985-SR-VI.5.8.3-8]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of c13d-occurs-depending-not-external: the same
      *> program with the violation removed. It compiles and prints
      *> its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D418C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9.
       01  M PIC 9 EXTERNAL.
       01  R EXTERNAL.
           05 T PIC X OCCURS 1 TO 3 DEPENDING ON M.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
