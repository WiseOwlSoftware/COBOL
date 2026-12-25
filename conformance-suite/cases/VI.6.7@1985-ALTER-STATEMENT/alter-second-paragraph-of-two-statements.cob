      *>--- conformance-case
      *> id: alter-second-paragraph-of-two-statements
      *> rules: [1985-SR-VI.6.7.3-1]
      *> flag: {kind: syntax, at: [85],
      *>    conflict: "the ALTER statement and the second paragraph"}
      *> control: alter-second-paragraph-of-two-statements-ok
      *> source-format: fixed
      *>---
      *> §1985:VI.6.7.3 SR1: "Procedure-name-1 is the name of a
      *> paragraph that contains a single sentence consisting of a GO
      *> TO statement without the DEPENDING phrase."
      *> The ALTER statement names two paragraphs. P1 complies; the
      *> sentence of P2 has a DISPLAY statement before the GO TO.
      *> Fails if neither the ALTER statement nor the sentence is
      *> reported, as by a compiler that checks the first
      *> procedure-name-1 only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALTSEC2.
       PROCEDURE DIVISION.
       P0.
<<         ALTER P1 TO PROCEED TO P2 P2 TO PROCEED TO P4.
       P1.
           GO TO P3.
       P2.
<<         DISPLAY "IN P2" GO TO P3.
       P3.
           DISPLAY "P3".
           STOP RUN.
       P4.
           DISPLAY "P4".
           STOP RUN.
