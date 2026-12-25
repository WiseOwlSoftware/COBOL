      *>--- conformance-case
      *> id: data-division-after-procedure-division-85-control
      *> rules: [1985-SR-X.2.2-p1, 1985-SR-X.2.3-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of data-division-after-procedure-division-85: the
      *> same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X22DC.
       DATA DIVISION.
       PROCEDURE DIVISION.
       P-1.
           DISPLAY "ORDER".
           STOP RUN.
