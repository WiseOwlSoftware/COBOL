      *>--- conformance-case
      *> id: picture-currency-last-before-minus-and-db
      *> rules: [2002-SR-13.16.38.2-23, 2014-SR-13.18.40.2-24]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.2 SR23 (§2014:13.18.40.2 SR24): the currency
      *> symbol may be "the rightmost symbol in character-string-1,
      *> optionally followed by one of the symbols" +, -, CR or DB. A
      *> has - and B has DB after it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICCSLST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 999$-.
       01  B PIC 999$DB.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE -12 TO A B
           DISPLAY "[" A "] [" B "]"
           MOVE 12 TO A B
           DISPLAY "[" A "] [" B "]"
           STOP RUN.
