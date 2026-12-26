      *>--- conformance-case
      *> id: r85-evaluate-condition-subject-item-object-control
      *> rules: [1985-SR-VI.6.13.3-6]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-evaluate-condition-subject-item-object: the
      *> object is a condition. Both truth values are true.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85EVCIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 99 VALUE 5.
       01  M PIC 99 VALUE 5.
       PROCEDURE DIVISION.
       P1.
           EVALUATE N = 5 WHEN M = 5
                   DISPLAY "HIT"
               WHEN OTHER
                   DISPLAY "MISS"
           END-EVALUATE.
           STOP RUN.
