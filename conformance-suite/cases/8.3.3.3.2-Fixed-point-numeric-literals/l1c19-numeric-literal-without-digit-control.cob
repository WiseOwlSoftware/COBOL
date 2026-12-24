      *>--- conformance-case
      *> id: l1c19-numeric-literal-without-digit-control
      *> rules: [SR-8.3.3.3.2-1, 2014-SR-8.3.1.2.2.1-1,
      *>    2002-SR-8.3.1.2.2.1-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> l1c19-numeric-literal-without-digit:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C19K-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC S9(4) VALUE 1.
       PROCEDURE DIVISION.
           ADD +1 TO N
           ADD +1 TO N
           DISPLAY "OK"
           STOP RUN.
