      *>--- conformance-case
      *> id: pb5924-pd-body-leading-sentence-85-control
      *> rules: [1985-SR-IV.6.4.1.4.2-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5924-pd-body-leading-sentence-85: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PDLEAD-C.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "LEAD".
       P1.
           DISPLAY "P1".
           STOP RUN.
