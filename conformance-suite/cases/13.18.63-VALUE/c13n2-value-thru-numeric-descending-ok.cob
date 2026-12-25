      *>--- conformance-case
      *> id: c13n2-value-thru-numeric-descending-ok
      *> rules: [SR-13.18.63.3-26, 2014-SR-13.18.63.2-21,
      *>    2002-SR-13.16.61.2-18, 1985-GR-VI.5.15.5-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of c13n2-value-thru-numeric-descending: the same
      *> program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2E53A2D52.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9 VALUE 3.
          88 C VALUE 2 THRU 5.
       PROCEDURE DIVISION.
       MAIN-P.
           IF C DISPLAY "C" ELSE DISPLAY "NOT-C" END-IF
           STOP RUN.
