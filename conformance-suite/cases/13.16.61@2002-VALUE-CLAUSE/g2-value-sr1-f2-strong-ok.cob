      *>--- conformance-case
      *> id: g2-value-sr1-f2-strong-ok
      *> rules: [SR-13.18.63.3-1, 2014-SR-13.18.63.2-1,
      *>    2002-SR-13.16.61.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2-value-sr1-f2-strong: the two type
      *> declarations have no STRONG phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A10VP1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ST TYPEDEF.
           05 S1 PIC X(2).
       01  OT TYPEDEF.
           05 E TYPE ST OCCURS 3 VALUES "AB" FROM (1).
       01  V TYPE OT.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY S1 (1) S1 (3).
           STOP RUN.
