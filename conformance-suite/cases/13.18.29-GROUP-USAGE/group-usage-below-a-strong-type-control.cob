      *>--- conformance-case
      *> id: group-usage-below-a-strong-type-control
      *> rules: [SR-13.18.29.3-1, 2014-SR-13.18.29.2-1,
      *>    2002-SR-13.16.27.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of group-usage-below-a-strong-type: the type
      *> declaration has no STRONG phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M28GUK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T IS TYPEDEF.
          05 G GROUP-USAGE NATIONAL.
             10 A PIC N(2).
       01 V TYPE T.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RUN"
           STOP RUN.
