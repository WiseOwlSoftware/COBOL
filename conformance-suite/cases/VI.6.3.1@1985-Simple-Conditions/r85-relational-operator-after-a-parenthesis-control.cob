      *>--- conformance-case
      *> id: r85-relational-operator-after-a-parenthesis-control
      *> rules: [1985-SR-VI.6.3.1.1-p4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-relational-operator-after-a-parenthesis: a
      *> space precedes GREATER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85ROAPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(3) VALUE 5.
       01  M PIC 9(3) VALUE 2.
       PROCEDURE DIVISION.
       P1.
           IF (N) GREATER M DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
