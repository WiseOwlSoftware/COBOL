      *>--- conformance-case
      *> id: exit-first-of-two-sentences
      *> rules: [1985-SR-VI.6.14.3-1, 2002-SR-14.8.13.2-1,
      *>    2014-SR-14.9.13.2-1, SR-14.9.14.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb397-exit-not-alone-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.14.3 SR1: "The EXIT statement shall appear in a
      *> sentence by itself that shall be the only sentence in the
      *> paragraph or in a section without paragraphs."
      *> (§2014:14.9.13.2 SR1, §2002:14.8.13.2 SR1, §1985:VI.6.14.3
      *> SR1 say the same of the paragraph.) Here EXIT is the first
      *> sentence of its paragraph and another follows. Fails if the
      *> marked line is accepted in silence, as by a compiler that
      *> looks only at what stands before EXIT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXFIRST2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "A".
       P-X.
<<         EXIT.
           DISPLAY "B".
           STOP RUN.
