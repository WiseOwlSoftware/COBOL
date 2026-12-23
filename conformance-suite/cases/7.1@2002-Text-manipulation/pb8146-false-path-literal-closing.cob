      *>--- conformance-case
      *> id: pb8146-false-path-literal-closing
      *> rules: [2002-SR-7.1-p2,
      *>     SR-8.3.5-5,
      *>     2002-SR-8.3.2-5,
      *>     2014-SR-8.3.2-5, 2014-SR-7.2-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.1 (§2002:7.1; §2014:7.2): "The following elements
      *> and the separators required to distinguish them shall be
      *> syntactically correct in the initial source text and library
      *> text". "The closing delimiter shall be immediately followed by
      *> one of the separators space, comma, semicolon, period, right
      *> parenthesis, or closing pseudo-text delimiter." (§2023:8.3.5
      *> SR5) A word follows the literal in the false path at once. Its
      *> control is pb8146_separated_literals.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8146F.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF 1 = 2
       >>IF 1 = 1
           DISPLAY "AB"ZZ1.
       >>END-IF
       >>END-IF
           DISPLAY "OK".
           STOP RUN.
