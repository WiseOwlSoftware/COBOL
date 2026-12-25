      *>--- conformance-case
      *> id: pb5195-alter-one-paragraph-section-85
      *> rules: [1985-SR-VI.6.7.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5195-alter-one-paragraph-section-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.7.3 SR1: "Procedure-name-1 is the name of a
      *> paragraph that contains a single sentence consisting of a GO
      *> TO statement without the DEPENDING phrase."
      *> S7 is the name of a section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5195AS.
       PROCEDURE DIVISION.
       S0 SECTION.
       P0.
<<         ALTER S7 TO PROCEED TO P3.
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
