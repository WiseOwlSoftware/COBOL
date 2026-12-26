      *>--- conformance-case
      *> id: pb5989-relop-or-equal-word-refused-85-control
      *> rules: [1985-SR-VI.6.3.1.1-p4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5989-relop-or-equal-word-refused-85: a space
      *> follows TO. 5 is greater than 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB89RLOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(3) VALUE 5.
       01  M PIC 9(3) VALUE 2.
       PROCEDURE DIVISION.
       P1.
           IF N GREATER THAN OR EQUAL TO (M)
               DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
