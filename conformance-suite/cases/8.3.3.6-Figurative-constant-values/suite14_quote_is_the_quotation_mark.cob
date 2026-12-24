      *>--- conformance-case
      *> id: suite14_quote_is_the_quotation_mark
      *> rules: [GR-8.3.3.6.4-8, 2002-GR-8.3.1.2.5.3-7,
      *>    2014-GR-8.3.1.2.5.3-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:8.3.1.2.5.3 GR7: "The quote format represents one or
      *> more of the quotation mark character ' " ' in the computer's
      *> runtime coded character set."
      *> One occurrence where the length is not given (DISPLAY), as
      *> many as the item holds in a MOVE and in a VALUE clause. It is
      *> never the apostrophe. The comparison with a literal that
      *> apostrophes bound shows the character.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14QUOTE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC X(2) VALUE QUOTES.
       01 X PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY QUOTE "A" QUOTE
           MOVE QUOTE TO X
           IF X = '"""' DISPLAY "THREE IN THE ITEM"
           ELSE DISPLAY "NOT THREE IN THE ITEM" END-IF
           IF V = '""' DISPLAY "TWO IN THE VALUE"
           ELSE DISPLAY "NOT TWO IN THE VALUE" END-IF
           IF X (1:1) = "'" DISPLAY "AN APOSTROPHE"
           ELSE DISPLAY "NO APOSTROPHE" END-IF
           STOP RUN.
