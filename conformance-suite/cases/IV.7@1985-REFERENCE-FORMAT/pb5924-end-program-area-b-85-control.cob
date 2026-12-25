      *>--- conformance-case
      *> id: pb5924-end-program-area-b-85-control
      *> rules: [1985-SR-IV.7.6-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5924-end-program-area-b-85: the same program
      *> without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENDBC.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "ENDB".
           STOP RUN.
       END PROGRAM ENDBC.
