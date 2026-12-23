      *>--- conformance-case
      *> id: pb8148-hyphen-line-after-floating-indicator
      *> rules: [SR-6.3.5-2, 2002-SR-6.2.5-p1, 2014-SR-6.3.5-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:6.3.6 (§2002:6.2.5; §2014:6.3.5; §1985:IV.7.2.3 in the
      *> same sense): "A blank line is one that contains only space
      *> characters between margin C and margin R". The line that holds
      *> a hyphen in column 7 and nothing else is not blank, so it, and
      *> not the line after it, is the line that continues the literal
      *> the floating indicator left open; it has no quotation symbol.
      *> Its control is pb8148_blank_line_in_literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8148F.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           DISPLAY "ABC"-
      -
               "DEF".
           STOP RUN.
