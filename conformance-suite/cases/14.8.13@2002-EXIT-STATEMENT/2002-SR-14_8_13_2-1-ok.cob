      *>--- conformance-case
      *> id: 2002-SR-14_8_13_2-1-ok
      *> rules: [1985-SR-VI.6.14.3-1, 2002-SR-14.8.13.2-1,
      *>    2014-SR-14.9.13.2-1, SR-14.9.14.3-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-14_8_13_2-1:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXITTST-C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM P1 THRU P2.
           DISPLAY "DONE".
           STOP RUN.
       P1.
           DISPLAY "P1".
       P2.
           DISPLAY "P2".
       P3.
           EXIT.
