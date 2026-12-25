      *>--- conformance-case
      *> id: dde-type-with-justified-ok
      *> rules: [2002-SR-13.14.2-13, 2014-SR-13.16.2-14, SR-13.16.3-14]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of dde-type-with-justified:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDETYJ-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF PIC X(4).
       01  A TYPE T.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
