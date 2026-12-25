      *>--- conformance-case
      *> id: r85-copy-gives-separators
      *> rules: [1985-SR-XII.2.3-7]
      *> accept: [85]
      *> files: [R85SEP.cpy]
      *> source-format: fixed
      *>---
      *> §1985:XII.2.3 SR7: "A COPY statement may be specified in the
      *> source program anywhere a character-string or a separator,
      *> other than the closing quotation mark, may occur".
      *> The COPY statement stands where the right parenthesis of a
      *> subscript and the period of the sentence belong, and the
      *> library text holds the two separators. The program shows B,
      *> the second element.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85SEPA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-T VALUE "AB".
           05  W-E PIC X OCCURS 2 TIMES.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY W-E (2 COPY R85SEP.
           STOP RUN.
