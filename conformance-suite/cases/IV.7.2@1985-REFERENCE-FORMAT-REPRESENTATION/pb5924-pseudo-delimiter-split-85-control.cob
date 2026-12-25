      *>--- conformance-case
      *> id: pb5924-pseudo-delimiter-split-85-control
      *> rules: [1985-SR-IV.7.2.2-p4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5924-pseudo-delimiter-split-85: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EQEQS-C.
       PROCEDURE DIVISION.
       P1.
           REPLACE
           ==AAA== BY =="OK"==.
           DISPLAY AAA.
           STOP RUN.
