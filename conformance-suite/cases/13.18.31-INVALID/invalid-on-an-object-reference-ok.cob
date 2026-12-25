      *>--- conformance-case
      *> id: invalid-on-an-object-reference-ok
      *> rules: [2002-SR-13.16.29.2-1, 2014-SR-13.18.31.2-1,
      *>    SR-13.18.31.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of invalid-on-an-object-reference:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVOBJ-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  Z PIC X VALUE "N".
<<     01  X PIC X INVALID WHEN Z = "Q".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
