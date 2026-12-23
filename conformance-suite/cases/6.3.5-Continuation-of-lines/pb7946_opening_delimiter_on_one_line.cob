      *>--- conformance-case
      *> id: pb7946_opening_delimiter_on_one_line
      *> rules: [SR-6.3.5-p6, 2002-SR-6.2.4-p7, 2014-SR-6.3.4-p7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB7946 - 6.3.5: "All characters composing any
      *> multiple-character separator or multiple-character indicator
      *> shall be specified on the same line". The opening delimiter of
      *> a hexadecimal literal is one: 8.3.5 rule 5 lists "the two
      *> contiguous characters B", B', N", N', X", and X'" among the
      *> separators. COBOL-2002: 6.2.4 and 8.3.2 rule 5. COBOL-2014:
      *> 6.3.4 and 8.3.2 item 5.
      *> The control: the line ends before the delimiter, which is
      *> whole on the next one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7946D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE
               X"4142" TO W.
           DISPLAY W.
           STOP RUN.
