      *>--- conformance-case
      *> id: value-one-of-several-literals-not-numeric-control
      *> rules: [2002-SR-13.16.61.2-2, 2014-SR-13.18.63.2-2,
      *>    SR-13.18.63.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of value-one-of-several-literals-not-numeric: the
      *> same program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALMIXC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  E PIC 9 OCCURS 3 VALUES ARE 1 2 3 FROM (1).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
