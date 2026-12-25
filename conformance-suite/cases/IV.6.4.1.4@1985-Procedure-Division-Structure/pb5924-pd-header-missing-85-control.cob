      *>--- conformance-case
      *> id: pb5924-pd-header-missing-85-control
      *> rules: [1985-SR-IV.6.4.1.4.1-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5924-pd-header-missing-85: the same program
      *> with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PDNOHDR-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W  PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "X".
           STOP RUN.
