      *>--- conformance-case
      *> id: 1985-SR-VI_6_7_3-1
      *> rules: [1985-SR-VI.6.7.3-1, 1985-SR-VI.6.15.3-2]
      *> flag: {kind: syntax, at: [85],
      *>    conflict: "the ALTER statement and the paragraph it names"}
      *> control: 1985-SR-VI_6_7_3-1-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.7.3 SR1: "Procedure-name-1 is the name of a
      *> paragraph that contains a single sentence consisting of a GO
      *> TO statement without the DEPENDING phrase."
      *> The sentence of P1 has a DISPLAY statement before the GO TO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALTR85.
       PROCEDURE DIVISION.
       P0.
<<         ALTER P1 TO PROCEED TO P3.
       P1.
<<         DISPLAY "IN P1" GO TO P2.
       P2.
           DISPLAY "P2".
           STOP RUN.
       P3.
           DISPLAY "P3".
           STOP RUN.
