      *>--- conformance-case
      *> id: pb5924-rel-op-paren-85-control
      *> rules: [1985-SR-VI.6.3.1.1-p4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5924-rel-op-paren-85: the same program
      *> without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5924PC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(3) VALUE 5.
       01  M PIC 9(3) VALUE 2.
       PROCEDURE DIVISION.
       P1.
           IF N GREATER (M) DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
