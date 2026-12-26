      *>--- conformance-case
      *> id: value-loses-its-leading-digit-control
      *> rules: [SR-13.18.63.3-2, 2014-SR-13.18.63.2-2,
      *>    2002-SR-13.16.61.2-2, 1985-SR-VI.5.15.3-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> value-loses-its-leading-digit:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VLEADDK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 99 VALUE 99.
       01  E PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE W TO E.
           DISPLAY E.
           STOP RUN.
