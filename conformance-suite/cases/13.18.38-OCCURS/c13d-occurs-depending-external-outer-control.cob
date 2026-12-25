      *>--- conformance-case
      *> id: c13d-occurs-depending-external-outer-control
      *> rules: [SR-13.18.38.3-21, 2014-SR-13.18.38.2-21,
      *>     2002-SR-13.16.36.2-19, 1985-SR-VI.5.8.3-8]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of c13d-occurs-depending-external-outer: the same
      *> program with the violation removed. It compiles and prints
      *> its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D435C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 EXTERNAL GLOBAL.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 2 TO N
           CALL "C13D435IC"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D435IC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  M PIC 9 EXTERNAL.
       01  R EXTERNAL.
           05 T PIC X OCCURS 1 TO 3 DEPENDING ON M.
       PROCEDURE DIVISION.
       MAIN-I.
           DISPLAY "OK".
       END PROGRAM C13D435IC.
       END PROGRAM C13D435C.
