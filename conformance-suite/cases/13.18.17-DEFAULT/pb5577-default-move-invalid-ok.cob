      *>--- conformance-case
      *> id: pb5577-default-move-invalid-ok
      *> rules: [SR-13.18.17.3-2, 2014-SR-13.18.17.2-2,
      *>    2002-SR-13.16.16.2-2]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of pb5577-default-move-invalid: the same program
      *> without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C25D4C0182.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IN-REC.
          05 IN-A     PIC A(2) DEFAULT "AB".
       PROCEDURE DIVISION.
           DISPLAY "DONE"
           STOP RUN.
