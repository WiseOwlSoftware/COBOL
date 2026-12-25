      *>--- conformance-case
      *> id: pb397-exit-not-alone
      *> rules: [1985-SR-VI.6.14.3-1, 2002-SR-14.8.13.2-1,
      *>    2014-SR-14.9.13.2-1, SR-14.9.14.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb397-exit-not-alone-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.14.3 SR1: "The EXIT statement shall appear in a
      *> sentence by itself that shall be the only sentence in the
      *> paragraph or in a section without paragraphs." (§2014:14.9.13.2
      *> SR1, §2002:14.8.13.2 SR1, §1985:VI.6.14.3 SR1 say the same of
      *> the paragraph.) Here EXIT is a sentence by itself, but its
      *> paragraph holds other sentences. Fails if the marked line is
      *> accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB397NEG1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "A".
<<         EXIT.
           DISPLAY "B".
           STOP RUN.
