      *>--- conformance-case
      *> id: pb397-exit-not-alone-ok
      *> rules: [1985-SR-VI.6.14.3-1, 2002-SR-14.8.13.2-1,
      *>    2014-SR-14.9.13.2-1, SR-14.9.14.3-1, 2002-GR-14.8.13.3-1,
      *>    2014-GR-14.9.13.3-1, GR-14.9.14.4-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of pb397-exit-not-alone:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB397NEG1-C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "A".
       P-X.
           EXIT.
       P-Y.
           DISPLAY "B".
           STOP RUN.
