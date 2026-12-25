      *>--- conformance-case
      *> id: g2-dde-redefines-typedef-ok
      *> rules: [2002-SR-13.14.2-3, 2014-SR-13.16.2-3, SR-13.16.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2-dde-redefines-typedef:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDE13-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(4) VALUE "ABCD".
       01  B IS TYPEDEF PIC X(4).
       PROCEDURE DIVISION.
           DISPLAY A
           STOP RUN.
