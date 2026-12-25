      *>--- conformance-case
      *> id: 2014-SR-13_18_32_2-3-control
      *> rules: [2002-SR-13.16.30.2-3, 2014-SR-13.18.32.2-3,
      *>    SR-13.18.32.3-3, 1985-SR-VI.5.6.3-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_32_2-3: the same program with the
      *> violation removed (no insertion symbol, category alphanumeric).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. J3ANEDC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC XXXX JUSTIFIED.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
