      *>--- conformance-case
      *> id: c13d-aligned-alphanumeric-group-control
      *> rules: [SR-13.18.1.3-1, 2014-SR-13.18.1.2-1,
      *>     2002-SR-13.16.1.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of c13d-aligned-alphanumeric-group: the same
      *> program with the violation removed. It compiles and prints
      *> its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D562C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05 H.
              10 A PIC X.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
