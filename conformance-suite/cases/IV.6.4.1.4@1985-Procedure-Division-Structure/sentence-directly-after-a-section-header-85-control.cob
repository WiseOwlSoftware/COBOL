      *>--- conformance-case
      *> id: sentence-directly-after-a-section-header-85-control
      *> rules: [1985-SR-IV.6.4.1.4.2-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of sentence-directly-after-a-section-header-85: a
      *> paragraph-name stands before the sentence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SECLEADC.
       PROCEDURE DIVISION.
       S1 SECTION.
       P0.
           DISPLAY "LEAD".
       P1.
           DISPLAY "P1".
           STOP RUN.
