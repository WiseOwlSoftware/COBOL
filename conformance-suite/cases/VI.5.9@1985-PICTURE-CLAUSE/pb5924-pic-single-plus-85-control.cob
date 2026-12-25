      *>--- conformance-case
      *> id: pb5924-pic-single-plus-85-control
      *> rules: [1985-SR-VI.5.9.6-p2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5924-pic-single-plus-85: the same program
      *> without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB59248C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC ++.
       PROCEDURE DIVISION.
       P1.
           MOVE 7 TO W.
           DISPLAY "[" W "]".
           STOP RUN.
