      *>--- conformance-case
      *> id: 1985-SR-X_5_4_3-1-ok
      *> rules: [1985-SR-X.5.4.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-X_5_4_3-1:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXITP-C.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "AFTER" EXIT PROGRAM.
           STOP RUN.
