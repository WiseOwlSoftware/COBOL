      *>--- conformance-case
      *> id: pb6498-perform-paragraph-of-duplicated-section-85
      *> rules: [1985-SR-IV.4.3.8.1-L2.1, 1985-SR-IV.4.3.8.1-L2.2]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> §1985:IV.4.3.8.1 SRL2.1: "uniqueness must be established through a sequence of qualifiers which
      *> precludes any ambiguity of reference"; SRL2.2: "A name can be qualified even though it does not
      *> need qualification". S1 is declared twice and P2 lies in only one of them, so the reference 
      *> P2 OF S1 identifies one paragraph and PERFORM runs it (alone and as a THRU range).
      *> Expected output computed from the rule: S1 P2, S1B P3, then P2 THRU P4 of the first S1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6498P.
       PROCEDURE DIVISION.
       S0 SECTION.
       P0.
           PERFORM P2 OF S1.
           PERFORM P3 OF S1.
           PERFORM P2 OF S1 THRU P4 OF S1.
           STOP RUN.
       S1 SECTION.
       P2.
           DISPLAY "S1 P2".
       P4.
           DISPLAY "S1 P4".
       S1 SECTION.
       P3.
           DISPLAY "S1B P3".
