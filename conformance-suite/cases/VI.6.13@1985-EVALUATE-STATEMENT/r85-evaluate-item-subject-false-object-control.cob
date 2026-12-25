      *>--- conformance-case
      *> id: r85-evaluate-item-subject-false-object-control
      *> rules: [1985-SR-VI.6.13.3-6]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-evaluate-item-subject-false-object: the
      *> subject is a condition, which is false.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85EVXFC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9V9 VALUE 1.
       01  I PIC 9 VALUE 1.
       01  X PIC X VALUE "A".
       PROCEDURE DIVISION.
       P1.
           EVALUATE X = "B" WHEN FALSE
                   DISPLAY "HIT"
               WHEN OTHER
                   DISPLAY "MISS"
           END-EVALUATE.
           STOP RUN.
