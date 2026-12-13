      *>--- conformance-case
      *> id: pb7033_copy_position_85
      *> rules: [1985-SR-XII.2.3-2, 1985-SR-XII.2.3-7]
      *> accept: [85]
      *> files: [PB7033C1.cpy, PB7033C2.cpy]
      *> source-format: fixed
      *>---
      *> §1985:XII.2.3 SR2: "The COPY statement must be preceded by a
      *> space and terminated by the separator period." SR7: "A COPY
      *> statement may be specified in the source program anywhere a
      *> character-string or a separator, other than the closing
      *> quotation mark, may occur except that a COPY statement must not
      *> occur within a COPY statement." Each COPY below follows a space
      *> and ends with a period. The first stands where a literal may
      *> stand, inside a DISPLAY statement: PB7033C1 holds the literal
      *> "B" and the period that ends the DISPLAY, so the statement
      *> reads DISPLAY "A" "B". The second stands where a statement may
      *> stand: PB7033C2 holds a DISPLAY statement without a period, so
      *> the text after the COPY statement, STOP RUN, continues the same
      *> sentence.
      *> The legs fail if either COPY is refused or the copied text
      *> lands elsewhere: the lines read AB and FROM C2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7033-CP.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "A" COPY PB7033C1.
           COPY PB7033C2.
           STOP RUN.
