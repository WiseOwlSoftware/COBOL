      *>--- conformance-case
      *> id: w73a_prefix_literal_beside_named_item
      *> rules: [SR-8.3.3.4.3-3, SR-8.3.3.5.3-4, SR-8.3.5-5,
      *>    2002-SR-8.3.1.2.3.2-3, 2014-SR-8.3.1.2.3.2-3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> kb/Work PB1441, PB1394 - a prefixed literal is one token
      *>  whatever its neighbour, and a data item named X, NX, B or BX
      *>  is an ordinary data-name beside it (8.3.5 rule 5: X" B" BX"
      *>  NX" are opening delimiters). Each prefixed literal stands
      *>  beside the data-name it resembles and is used, but only what
      *>  every implementation gives is shown: X, B, BX and NX each show
      *>  their own value, and BX"A" is compared with B"1010" (8.3.3.4.4
      *>  GR5, one hex digit is four boolean characters). What X"4142"
      *>  and NX"0041" name, and how a literal is shown, rest on the
      *>  implementor's character sets.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W73APFX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3) VALUE "ZZZ".
       01 B PIC X(3) VALUE "QQQ".
       01 BX PIC X(3) VALUE "BBB".
       01 NX PIC X(3) VALUE "NNN".
       01 BB PIC 1(4) USAGE BIT.
       01 NA PIC N(1).
       01 NA-X PIC X(2).
       01 B2 PIC 1(2) USAGE BIT.
       PROCEDURE DIVISION.
           MOVE X"4142" TO NA-X.
           DISPLAY X.
           MOVE B"01" TO B2.
           DISPLAY B.
           MOVE BX"A" TO BB.
           IF BB = B"1010" DISPLAY BX " 1010" ELSE DISPLAY BX " BAD"
           END-IF.
           MOVE NX"0041" TO NA.
           DISPLAY NX.
           STOP RUN.
