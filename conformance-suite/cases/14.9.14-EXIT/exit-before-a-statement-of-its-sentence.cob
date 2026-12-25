      *>--- conformance-case
      *> id: exit-before-a-statement-of-its-sentence
      *> rules: [1985-SR-VI.6.14.3-1, 2002-SR-14.8.13.2-1,
      *>    2014-SR-14.9.13.2-1, SR-14.9.14.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb397-exit-not-alone-ok
      *> source-format: fixed
      *>---
      *> §1985:VI.6.14.3 SR1: "The EXIT statement must appear only in a
      *> sentence by itself and comprise the only sentence in the
      *> paragraph." (§2002:14.8.13.2 SR1, §2014:14.9.13.2 SR1 and
      *> §2023:14.9.14.3 SR1 say the same.) The sentence is the only one
      *> of the paragraph P-X, and a DISPLAY statement follows EXIT in
      *> it. Fails if only a statement before EXIT is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXITBST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "A".
       P-X.
<<         EXIT DISPLAY "X".
       P-Y.
           DISPLAY "B".
           STOP RUN.
