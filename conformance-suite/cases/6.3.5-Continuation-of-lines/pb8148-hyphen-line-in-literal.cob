      *>--- conformance-case
      *> id: pb8148-hyphen-line-in-literal
      *> rules: [SR-6.3.5-2,
      *>     1985-SR-IV.7.2.2-p2,
      *>     1985-SR-IV.7.2.3-p1,
      *>     2002-SR-6.2.5-p1, 2014-SR-6.3.5-p1]
      *> source-format: fixed
      *>---
      *> §2023:6.3.6 (§2002:6.2.5; §2014:6.3.5; §1985:IV.7.2.3 in the
      *> same sense): "A blank line is one that contains only space
      *> characters between margin C and margin R". The indicator area
      *> lies between them, so the line that holds a hyphen in column 7
      *> and nothing else is not blank: it is the continuation line of
      *> the literal, and its first nonblank character is not the
      *> quotation symbol, for it has none. Its control is
      *> pb8148_hyphen_line_between_words.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8148L.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           DISPLAY "ABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJAB
      -
      -    "END".
           STOP RUN.
