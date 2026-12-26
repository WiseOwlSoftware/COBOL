      *>--- conformance-case
      *> id: pb7780_floating_on_separator_continuation
      *> rules: [SR-6.2.3.2-5, 2002-SR-6.1.2.1-5, 2014-SR-6.2.2.1-5,
      *>    2002-GR-6.4-7, GR-6.5-6, 2014-GR-6.5-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> 6.2.3.2 SR5: 'A floating literal continuation indicator shall
      *> not be specified on a line that contains a fixed literal
      *> continuation indicator.' The hyphen below continues a line that
      *> ends in a left parenthesis: no literal is continued, and 6.5
      *> appends 'the content of the program-text area, beginning with
      *> the first non-space character' ('otherwise', beside the arm of a
      *> continued literal). The literal that begins on that line is
      *> continued by the floating indicator alone. A compiler that
      *> reads every column-7 hyphen as a literal's refuses the program
      *> (kb/Work PB7780).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7780S.
       PROCEDURE DIVISION.
           DISPLAY FUNCTION UPPER-CASE (
      -    "ab"-
           "cd").
           STOP RUN.
