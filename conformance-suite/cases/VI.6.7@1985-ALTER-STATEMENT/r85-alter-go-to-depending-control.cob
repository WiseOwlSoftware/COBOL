      *>--- conformance-case
      *> id: r85-alter-go-to-depending-control
      *> rules: [1985-SR-VI.6.7.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-alter-go-to-depending: the same program
      *> without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85ALGDC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P0.
           ALTER P1 TO PROCEED TO P3.
       P1.
           GO TO P2.
       P2.
           DISPLAY "P2".
           STOP RUN.
       P3.
           DISPLAY "P3".
           STOP RUN.
