      *>--- conformance-case
      *> id: r85-alter-to-a-section
      *> rules: [1985-SR-VI.6.7.3-2, 1985-GR-VI.6.7.4-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.7.3 SR2: "Procedure-name-2 is the name of a
      *> paragraph or section in the Procedure Division."
      *> P1 is altered to proceed to the section S2, so its GO TO goes
      *> to the first paragraph of S2 and passes the paragraphs
      *> between.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85ALSE.
       PROCEDURE DIVISION.
       S1 SECTION.
       P0.
           ALTER P1 TO PROCEED TO S2.
       P1.
           GO TO P2.
       P2.
           DISPLAY "P2 NOT ALTERED".
           STOP RUN.
       S2 SECTION.
       Q1.
           DISPLAY "Q1 OF S2".
       Q2.
           DISPLAY "Q2 OF S2".
           STOP RUN.
