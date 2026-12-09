      *>--- conformance-case
      *> id: pb6498-reference-to-duplicated-section-name-85
      *> rules: [1985-SR-IV.4.3.8.1-L2.1]
      *> source-format: fixed
      *>---
      *> §1985:IV.4.3.8.1 SRL2.1: "uniqueness must be established through a sequence of qualifiers which
      *> precludes any ambiguity of reference". S1 is declared as a SECTION twice, and a section-name
      *> has no qualifier that could separate the two, so PERFORM S1 and GO TO S1 each leave an
      *> ambiguous reference: refused, saying the section can only be renamed. (Either statement alone
      *> fails the leg: the refusal is per reference.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6498S.
       PROCEDURE DIVISION.
       S0 SECTION.
       P0.
           PERFORM S1.
           GO TO S1.
           STOP RUN.
       S1 SECTION.
       P2.
           DISPLAY "S1 P2".
       S1 SECTION.
       P3.
           DISPLAY "S1B P3".
