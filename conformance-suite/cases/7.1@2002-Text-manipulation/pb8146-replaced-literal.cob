      *>--- conformance-case
      *> id: pb8146-replaced-literal
      *> rules: [2002-SR-7.1-p2, SR-8.3.5-5, 2002-SR-8.3.2-5,
      *>    2014-SR-8.3.2-5, 2014-SR-7.2-p2, SR-7.2.1-p2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb8146-replaced-literal-control
      *> source-format: fixed
      *>---
      *> §2023:7.2.1 (§2002:7.1; §2014:7.2): "The following elements
      *> and the separators required to distinguish them shall be
      *> syntactically correct in the initial source text and library
      *> text". The literal of the initial text begins against the word
      *> TAG. The REPLACE statement takes that word away, so the text
      *> it gives is correct; the rule is the initial text's.
      *> Fails if a literal's separators are looked at only after the
      *> replacement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8146R.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           REPLACE ==TAG== BY ====.
<<         DISPLAY TAG"A".
           REPLACE OFF.
           STOP RUN.
