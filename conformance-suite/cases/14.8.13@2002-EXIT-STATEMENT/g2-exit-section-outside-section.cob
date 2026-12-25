      *>--- conformance-case
      *> id: g2-exit-section-outside-section
      *> rules: [2002-SR-14.8.13.2-11, 2014-SR-14.9.13.2-11,
      *>    SR-14.9.14.3-9]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2-exit-section-outside-section-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.14.3 SR9 (§2014:14.9.13.2 SR11, §2002:14.8.13.2
      *> SR11): "The EXIT statement with the SECTION phrase may be
      *> specified only in a section." This program has none. The
      *> control adds section headers. Fails if the marked line is
      *> accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EXN11.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "M".
<<         EXIT SECTION.
       P1.
           DISPLAY "P1" STOP RUN.
