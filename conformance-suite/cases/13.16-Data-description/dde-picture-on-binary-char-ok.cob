      *>--- conformance-case
      *> id: dde-picture-on-binary-char-ok
      *> rules: [2002-SR-13.14.2-8, 2014-SR-13.16.2-8, SR-13.16.3-8]
      *> accept: {from: 2002}
      *> requires: [A.3-16]
      *> source-format: fixed
      *>---
      *> The control of dde-picture-on-binary-char: the same program
      *> without the PICTURE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7APU01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X USAGE BINARY-CHAR.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
