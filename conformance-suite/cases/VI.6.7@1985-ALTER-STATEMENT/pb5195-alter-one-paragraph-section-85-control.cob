      *>--- conformance-case
      *> id: pb5195-alter-one-paragraph-section-85-control
      *> rules: [1985-SR-VI.6.7.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5195-alter-one-paragraph-section-85: ALTER
      *> names the paragraph of the section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5195ASC.
       PROCEDURE DIVISION.
       S0 SECTION.
       P0.
           ALTER P7 TO PROCEED TO P3.
           GO TO S7.
       S7 SECTION.
       P7.
           GO TO P2.
       S8 SECTION.
       P2.
           DISPLAY "P2 NOT ALTERED".
           STOP RUN.
       P3.
           DISPLAY "P3 ALTERED".
           STOP RUN.
