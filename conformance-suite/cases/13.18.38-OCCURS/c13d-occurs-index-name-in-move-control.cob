      *>--- conformance-case
      *> id: c13d-occurs-index-name-in-move-control
      *> rules: [SR-13.18.38.3-7, 2014-SR-13.18.38.2-7,
      *>     2002-SR-13.16.36.2-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of c13d-occurs-index-name-in-move: the same
      *> program with the violation removed. It compiles and prints
      *> its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D408C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9.
       01  R.
           05 T PIC X OCCURS 3 INDEXED BY IX.
       PROCEDURE DIVISION.
           SET IX TO 1
           SET N TO IX
           DISPLAY "OK"
           STOP RUN.
