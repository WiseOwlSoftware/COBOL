      *>--- conformance-case
      *> id: c13n2-value-dynamic-no-to-same-entry-ok
      *> rules: [SR-13.18.63.3-22, 2014-SR-13.18.63.2-19]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> The control of c13n2-value-dynamic-no-to-same-entry: the same
      *> program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C277214580.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 T PIC X OCCURS DYNAMIC VALUE "a" FROM (1) TO (2).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY T(1)
           STOP RUN.
