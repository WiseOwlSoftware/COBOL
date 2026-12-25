      *>--- conformance-case
      *> id: c13d-occurs-key-variable-length-group-control
      *> rules: [SR-13.18.38.3-9, 2014-SR-13.18.38.2-9]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> The control of c13d-occurs-key-variable-length-group: the
      *> same program with the violation removed. It compiles and
      *> prints its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D440C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05 T OCCURS 3 ASCENDING KEY IS J.
              10 K.
                 15 D PIC X DYNAMIC LENGTH.
              10 J PIC X.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
