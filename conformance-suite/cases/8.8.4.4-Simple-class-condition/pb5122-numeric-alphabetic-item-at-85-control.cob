      *>--- conformance-case
      *> id: pb5122-numeric-alphabetic-item-at-85-control
      *> rules: [1985-GR-VI.6.3.1.2-p5, SR-8.8.4.4.3-8]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5122-numeric-alphabetic-item-at-85: the item
      *> tested is alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5122NAC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  AL PIC AAA VALUE "ABC".
       01  AN PIC XXX VALUE "ABC".
       PROCEDURE DIVISION.
       P1.
           IF AN IS NUMERIC DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
