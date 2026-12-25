      *>--- conformance-case
      *> id: r85-level-88-without-value-control
      *> rules: [1985-GR-VI.5.15.5-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-level-88-without-value: the same program
      *> without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P8588NVC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
           88  B VALUE 1.
       PROCEDURE DIVISION.
       P1.
           IF B DISPLAY "TRUE" ELSE DISPLAY "FALSE".
           STOP RUN.
