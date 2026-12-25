      *>--- conformance-case
      *> id: r85-evaluate-noninteger-subject-and-item-control
      *> rules: [1985-SR-VI.6.13.3-6]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-evaluate-noninteger-subject-and-item: the
      *> subject is an integer item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85EVNIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9V9 VALUE 1.
       01  I PIC 9 VALUE 1.
       01  X PIC X VALUE "A".
       PROCEDURE DIVISION.
       P1.
           EVALUATE I WHEN X
                   DISPLAY "HIT"
               WHEN OTHER
                   DISPLAY "MISS"
           END-EVALUATE.
           STOP RUN.
