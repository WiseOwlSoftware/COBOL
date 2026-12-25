      *>--- conformance-case
      *> id: c13d-entry-name-qualified-control
      *> rules: [SR-13.18.20.3-1, 2014-SR-13.18.20.2-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of c13d-entry-name-qualified: the same program
      *> with the violation removed. It compiles and prints its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D551C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05 A PIC X.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
