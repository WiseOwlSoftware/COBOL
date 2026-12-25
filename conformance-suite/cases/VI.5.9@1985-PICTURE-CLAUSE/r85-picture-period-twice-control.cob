      *>--- conformance-case
      *> id: r85-picture-period-twice-control
      *> rules: [1985-GR-VI.5.9.4-7, 1985-GR-VI.5.9.4-6]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-picture-period-twice: the same program
      *> without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85PTTWC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 99.999.
       PROCEDURE DIVISION.
       P1.
           MOVE 1.25 TO W.
           DISPLAY "[" W "]".
           STOP RUN.
