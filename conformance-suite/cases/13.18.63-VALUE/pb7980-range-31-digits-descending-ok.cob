      *>--- conformance-case
      *> id: pb7980-range-31-digits-descending-ok
      *> rules: [SR-13.18.63.3-26, 2014-SR-13.18.63.2-21,
      *>    2002-SR-13.16.61.2-18]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb7980-range-31-digits-descending: the same program
      *> without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C26CAE1B1F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(31) VALUE 5.
          88 C VALUE
             1234567890123456789012345678900
             THRU 1234567890123456789012345678901.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
