      *>--- conformance-case
      *> id: pb8146-directive-operand-literal
      *> rules: [2002-SR-7.1-p2,
      *>     SR-8.3.5-5,
      *>     2002-SR-8.3.2-5,
      *>     2014-SR-8.3.2-5, 2014-SR-7.2-p2]
      *> source-format: fixed
      *>---
      *> §2023:7.2.1 (§2002:7.1; §2014:7.2): "The following elements
      *> and the separators required to distinguish them shall be
      *> syntactically correct in the initial source text and library
      *> text". Compiler directives and literals are among the
      *> elements. "The closing delimiter shall be immediately followed
      *> by one of the separators space, comma, semicolon, period,
      *> right parenthesis, or closing pseudo-text delimiter."
      *> (§2023:8.3.5 SR5) The relational operator follows the first
      *> literal at once.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8146D.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF "A"= "A"
           DISPLAY "OK".
       >>END-IF
           STOP RUN.
