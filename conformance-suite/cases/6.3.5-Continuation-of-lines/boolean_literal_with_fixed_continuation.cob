      *>--- conformance-case
      *> id: boolean_literal_with_fixed_continuation
      *> rules: [SR-6.3.5-1, 2014-SR-6.3.4-1, 2002-SR-6.2.4-1, GR-6.5-6,
      *>    2014-GR-6.5-6, 2002-GR-6.4-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:6.3.5 item 1: continuation is indicated when a line ends
      *> within a boolean literal without a closing delimiter and the
      *> next line has the fixed continuation indicator. §2023:6.5 item
      *> 6 a): the content after the quotation symbol of that line "is
      *> appended immediately to the right of the last character". The
      *> two parts make B"10100101".
      *> The last digit of the first part is in position 72, so no space
      *> comes into the literal. A compiler that loses the second part
      *> has 10100000 in B and displays the second line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLFIX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 1(8) VALUE                                        B"1010
      -    "0101".
       PROCEDURE DIVISION.
       MAIN-P.
           IF B = B"10100101" DISPLAY "JOINED".
           IF B = B"10100000" DISPLAY "FIRST PART ALONE".
           STOP RUN.
