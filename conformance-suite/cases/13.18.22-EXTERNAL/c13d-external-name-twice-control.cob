      *>--- conformance-case
      *> id: c13d-external-name-twice-control
      *> rules: [SR-13.18.22.3-2, 2014-SR-13.18.22.2-2,
      *>     2002-SR-13.16.20.2-2, 1985-SR-X.4.5.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of c13d-external-name-twice: the same program
      *> with the violation removed. It compiles and prints its line.
      *> The entry of G has a subordinate A without the EXTERNAL clause:
      *> the rule is of two entries that both have the clause, so the
      *> name of an external record may be used there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D511C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X EXTERNAL.
       01  B PIC X EXTERNAL.
       01  G.
           05  A PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
