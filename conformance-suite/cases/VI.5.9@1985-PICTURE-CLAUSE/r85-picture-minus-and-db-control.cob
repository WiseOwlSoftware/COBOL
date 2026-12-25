      *>--- conformance-case
      *> id: r85-picture-minus-and-db-control
      *> rules: [1985-GR-VI.5.9.4-8]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-picture-minus-and-db: DB alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85MDBC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 99DB.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE -5 TO W.
           DISPLAY "[" W "]".
           STOP RUN.
