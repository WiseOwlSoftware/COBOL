      *>--- conformance-case
      *> id: pb6018-missing-period-before-paragraph-85-control
      *> rules: [1985-SR-IV.7.3.3-p3, 1985-GR-IV.6.4.1.2-p3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb6018-missing-period-before-paragraph-85: the
      *> separator period ends the sentence before P1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOPERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X VALUE "A".
       PROCEDURE DIVISION.
       P0.
           MOVE "B" TO A.
       P1.
           DISPLAY A.
           STOP RUN.
