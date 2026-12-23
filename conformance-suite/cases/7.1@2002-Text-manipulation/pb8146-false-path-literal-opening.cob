      *>--- conformance-case
      *> id: pb8146-false-path-literal-opening
      *> rules: [2002-SR-7.1-p2,
      *>     SR-8.3.5-5,
      *>     2002-SR-8.3.2-5,
      *>     2014-SR-8.3.2-5, 2014-SR-7.2-p2]
      *> source-format: fixed
      *>---
      *> §2023:7.2.1 (§2002:7.1; §2014:7.2): "The following elements
      *> and the separators required to distinguish them shall be
      *> syntactically correct in the initial source text and library
      *> text". "The opening delimiter shall be immediately preceded by
      *> a space, left parenthesis, or opening pseudo-text delimiter."
      *> (§2023:8.3.5 SR5) The literal in the false path begins against
      *> the word before it. Its control is pb8146_separated_literals.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8146O.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF 1 = 2
           DISPLAY"AB".
       >>END-IF
           DISPLAY "OK".
           STOP RUN.
