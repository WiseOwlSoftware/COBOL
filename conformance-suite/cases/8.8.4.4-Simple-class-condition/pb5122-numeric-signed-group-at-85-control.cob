      *>--- conformance-case
      *> id: pb5122-numeric-signed-group-at-85-control
      *> rules: [1985-GR-VI.6.3.1.2-p5, SR-8.8.4.4.3-8]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5122-numeric-signed-group-at-85: the group
      *> tested holds no signed item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5122NGC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GS.
           05  S1 PIC S99 VALUE 12.
           05  S2 PIC XX VALUE "12".
       01  GU.
           05  U1 PIC 99 VALUE 12.
           05  U2 PIC XX VALUE "12".
       PROCEDURE DIVISION.
       P1.
           IF GU IS NUMERIC DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
