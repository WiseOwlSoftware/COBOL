      *>--- conformance-case
      *> id: exit-not-alone-in-section-without-paragraphs
      *> rules: [SR-14.9.14.3-1]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: exit-not-alone-in-section-without-paragraphs-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.14.3 SR1: the EXIT sentence "shall be the only
      *> sentence in the paragraph or in a section without paragraphs."
      *> S2 has no paragraph-name, and it holds a DISPLAY sentence
      *> beside EXIT. Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXNSWP.
       PROCEDURE DIVISION.
       S1 SECTION.
       M1.
           PERFORM S2.
           DISPLAY "DONE".
           STOP RUN.
       S2 SECTION.
           DISPLAY "A".
<<         EXIT.
