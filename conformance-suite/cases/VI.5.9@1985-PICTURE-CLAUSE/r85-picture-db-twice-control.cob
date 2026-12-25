      *>--- conformance-case
      *> id: r85-picture-db-twice-control
      *> rules: [1985-GR-VI.5.9.4-7, 1985-GR-VI.5.9.4-6]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-picture-db-twice: the same program without
      *> the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85DBTWC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 99DB.
       PROCEDURE DIVISION.
       P1.
           MOVE -7 TO W.
           DISPLAY "[" W "]".
           STOP RUN.
