      *>--- conformance-case
      *> id: pb6498-paragraph-in-both-duplicated-sections-85
      *> rules: [1985-SR-IV.4.3.8.1-L2.1]
      *> source-format: fixed
      *>---
      *> §1985:IV.4.3.8.1 SRL2.1: "uniqueness must be established through a sequence of qualifiers which
      *> precludes any ambiguity of reference"; SRL2.2: "A name can be qualified even though it does not
      *> need qualification". S1 is declared twice and P2 lies in only one of them, so the reference 
      *> P2 lies in BOTH sections named S1, so P2 OF S1 is a nonunique paragraph reference
      *> and no qualifier separates the two: refused, naming the paragraph reference.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6498D.
       PROCEDURE DIVISION.
       S0 SECTION.
       P0.
           PERFORM P2 OF S1.
           STOP RUN.
       S1 SECTION.
       P2.
           DISPLAY "S1 P2".
       S1 SECTION.
       P2.
           DISPLAY "S1B P2".
