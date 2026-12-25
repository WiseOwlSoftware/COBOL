      *>--- conformance-case
      *> id: directive-between-the-lines-of-a-literal
      *> rules: [SR-7.3.3-8, 2014-SR-7.3.2-8, 2002-SR-7.2.2-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: directive_after_a_continued_literal
      *> source-format: fixed
      *>---
      *> §2023:7.3.3 SR8 (§2014:7.3.2 SR8, §2002:7.2.2 SR8): a compiler
      *> directive may be specified anywhere except "between the lines
      *> of a continued character-string". The marked line stands
      *> between the two lines of a literal that the floating literal
      *> continuation indicator continues.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIRCONT.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "AB"-
<<     >>DEFINE X AS 1
               "CD".
           STOP RUN.
