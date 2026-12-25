      *>--- conformance-case
      *> id: c13d-occurs-level-66-control
      *> rules: [SR-13.18.38.3-1, 2014-SR-13.18.38.2-1,
      *>     2002-SR-13.16.36.2-1, 1985-SR-VI.5.8.3-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of c13d-occurs-level-66: the same program with
      *> the violation removed. It compiles and prints its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D432C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05 A PIC X.
           05 B PIC X.
       66  C RENAMES A THRU B.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
