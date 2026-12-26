      *>--- conformance-case
      *> id: r85-evaluate-true-subject-literal-object-control
      *> rules: [1985-SR-VI.6.13.3-6]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-evaluate-true-subject-literal-object: the
      *> object is a condition, and it is true.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85EVTLC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 99 VALUE 5.
       01  M PIC 99 VALUE 5.
       PROCEDURE DIVISION.
       P1.
           EVALUATE TRUE WHEN M = 5
                   DISPLAY "HIT"
               WHEN OTHER
                   DISPLAY "MISS"
           END-EVALUATE.
           STOP RUN.
