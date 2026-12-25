      *>--- conformance-case
      *> id: section-word-in-a-qualifier-control
      *> rules: [1985-SR-IV.4.3.8.1-L2.6]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of section-word-in-a-qualifier: the same program
      *> with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SECWORD-C.
       PROCEDURE DIVISION.
       S1 SECTION.
       P1.
           PERFORM P2 OF S2.
           STOP RUN.
       S2 SECTION.
       P2.
           DISPLAY "OK".
