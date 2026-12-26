      *>--- conformance-case
      *> id: exit-second-of-two-sentences
      *> rules: [1985-SR-VI.6.14.3-1, 2002-SR-14.8.13.2-1,
      *>    2014-SR-14.9.13.2-1, SR-14.9.14.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb397-exit-not-alone-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.14.3 SR1 (§2014:14.9.13.2 SR1, §2002:14.8.13.2 SR1,
      *> §1985:VI.6.14.3 SR1 the same of the paragraph): "The EXIT
      *> statement shall appear in a sentence by itself that shall be
      *> the only sentence in the paragraph". EXIT is a sentence by
      *> itself and the last one of P-X, and another stands before it.
      *> Fails if a compiler looks only at what follows EXIT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXSECND2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "A".
       P-X.
           DISPLAY "B".
<<         EXIT.
       P-Y.
           DISPLAY "C".
           STOP RUN.
