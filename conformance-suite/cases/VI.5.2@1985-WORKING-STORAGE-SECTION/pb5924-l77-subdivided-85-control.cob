      *>--- conformance-case
      *> id: pb5924-l77-subdivided-85-control
      *> rules: [1985-SR-VI.5.2.2-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5924-l77-subdivided-85: the same program with
      *> the subdivided item at level 01 (§1985:VI.5.2.2 p1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB59246C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A. 05  B PIC X.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "X".
           STOP RUN.
