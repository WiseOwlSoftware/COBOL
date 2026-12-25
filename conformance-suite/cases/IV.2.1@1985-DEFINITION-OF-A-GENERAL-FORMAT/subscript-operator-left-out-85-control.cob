      *>--- conformance-case
      *> id: subscript-operator-left-out-85-control
      *> rules: [1985-SR-IV.2.1.7-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of subscript-operator-left-out-85: the same program
      *> with the operator. I is 2, so E (I + 1) is the third element.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCSIGN-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T VALUE "PQRS".
           05  E PIC X OCCURS 4 TIMES.
       01  I PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       P1.
           DISPLAY E (I + 1).
           STOP RUN.
