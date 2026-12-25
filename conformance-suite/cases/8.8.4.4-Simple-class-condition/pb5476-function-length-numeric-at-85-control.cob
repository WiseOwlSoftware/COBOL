      *>--- conformance-case
      *> id: pb5476-function-length-numeric-at-85-control
      *> rules: [1985-SR-VI.6.3.1.2-p3, SR-8.8.4.4.3-8]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> The control of pb5476-function-length-numeric-at-85: the
      *> function is alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5476NC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X5 PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
       P1.
           IF FUNCTION REVERSE (X5) IS NUMERIC
               DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
