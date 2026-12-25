      *>--- conformance-case
      *> id: pb5122-numeric-comp-item-at-85-control
      *> rules: [1985-SR-VI.6.3.1.2-p3, SR-8.8.4.4.3-8]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5122-numeric-comp-item-at-85: the usage of
      *> the item tested is DISPLAY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5122NCC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CP PIC 999 COMP VALUE 123.
       01  DP PIC 999 VALUE 123.
       PROCEDURE DIVISION.
       P1.
           IF DP IS NUMERIC DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
