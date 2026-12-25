      *>--- conformance-case
      *> id: section-word-in-a-qualifier
      *> rules: [1985-SR-IV.4.3.8.1-L2.6]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: section-word-in-a-qualifier-control
      *>---
      *> §1985:IV.4.3.8.1 SRL2.6: "When a paragraph-name is qualified by
      *> a section-name, the word SECTION must not appear."
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SECWORD.
       PROCEDURE DIVISION.
       S1 SECTION.
       P1.
<<         PERFORM P2 OF SECTION S2.
           STOP RUN.
       S2 SECTION.
       P2.
           DISPLAY "OK".
