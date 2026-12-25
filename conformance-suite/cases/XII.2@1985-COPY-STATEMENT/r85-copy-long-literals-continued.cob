      *>--- conformance-case
      *> id: r85-copy-long-literals-continued
      *> rules: [1985-GR-XII.2.4-9]
      *> accept: [85]
      *> files: [R85LONG.cpy]
      *> source-format: fixed
      *>---
      *> §1985:XII.2.4 GR9: "If any literal specified as literal-2 or
      *> within pseudo-text-2 or library text is of too great length to
      *> be accommodated on a single line without continuation to
      *> another line in the resultant program and the literal is not
      *> being placed on a debugging line, additional continuation
      *> lines are introduced which contain the remainder of the
      *> literal."
      *> Literal-2 for XX has 120 characters and XX stands late on its
      *> line. The library literal of 40 characters follows YY, and the
      *> literal for YY is so long that the line cannot hold both. The
      *> program shows each literal whole.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85LONGA.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY R85LONG REPLACING
               XX BY "ABCDEFGHIJ0123456789ABCDEFGHIJ0123456789ABCDEFGHIJ
      -    "0123456789ABCDEFGHIJ0123456789ABCDEFGHIJ0123456789ABCDEFGHIJ
      -    "0123456789"
               YY BY
               "THE WORD THAT TAKES THE PLACE OF YY HAS MANY MORE ".
           STOP RUN.
