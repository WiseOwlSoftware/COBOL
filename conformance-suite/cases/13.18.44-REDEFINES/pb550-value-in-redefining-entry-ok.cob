      *>--- conformance-case
      *> id: pb550-value-in-redefining-entry-ok
      *> rules: [SR-13.18.44.3-9, SR-13.18.63.3-12,
      *>    2014-SR-13.18.44.2-9, 2014-SR-13.18.63.2-11,
      *>    2002-SR-13.16.42.2-10, 2002-SR-13.16.61.2-10,
      *>    1985-GR-VI.5.15.6-2, 1985-SR-VI.5.10.3-9]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of pb550-value-in-redefining-entry: the same program
      *> without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C253CD4F01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
           05 A PIC X(4) VALUE "AAAA".
           05 B REDEFINES A PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "[" A "|" B "]"
           STOP RUN.
