      *>--- conformance-case
      *> id: r85-copy-for-closing-quotation-mark
      *> rules: [1985-SR-XII.2.3-7, 1985-SR-IV.4.2.2.2.1-p1]
      *> flag: {kind: syntax, at: [85], unclosed: "the literal has no
      *>    closing quotation mark"}
      *> control: r85-copy-for-closing-quotation-mark-control
      *> files: [R85QUOT.cpy]
      *> source-format: fixed
      *>---
      *> §1985:XII.2.3 SR7: "A COPY statement may be specified in the
      *> source program anywhere a character-string or a separator,
      *> other than the closing quotation mark, may occur". The words
      *> COPY R85QUOT stand where the closing quotation mark of the
      *> literal belongs, and the library text holds the mark and a
      *> period.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85D7F.
       PROCEDURE DIVISION.
       MAIN-P.
<<         DISPLAY "A COPY R85QUOT.
           STOP RUN.
