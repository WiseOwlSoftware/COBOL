      *>--- conformance-case
      *> id: c13n2-group-value-synchronized-ok
      *> rules: [SR-13.18.63.3-14, 2002-SR-13.16.61.2-12,
      *>    2014-SR-13.18.63.2-13, 1985-GR-VI.5.15.6-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of c13n2-group-value-synchronized: the same program
      *> without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C287C02490.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G VALUE "AB".
          05 A PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
