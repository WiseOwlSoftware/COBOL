      *>--- conformance-case
      *> id: suite14_national_numeric_after_bit_item
      *> rules: [2014-GR-8.5.1.5.2-p1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.5.1.5.2: "Alignment of data items of usage national is
      *> at a natural national character boundary."
      *> G has a bit item of one position before each of three items of
      *> usage national: numeric, numeric-edited and national, of two
      *> characters each. A national character has two bytes here and
      *> begins at a byte, so each bit item takes one byte: 3 * (1 + 2
      *> * 2) is 15. Were the bits not followed by a boundary, G would
      *> have 13 bytes. The number of bytes of a national character is
      *> the implementor's, so this test is of WiseOwl alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W8A976B6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           02  B1 PIC 1 USAGE BIT.
           02  V1 PIC 9(2) USAGE NATIONAL.
           02  B2 PIC 1 USAGE BIT.
           02  V2 PIC Z9 USAGE NATIONAL.
           02  B3 PIC 1 USAGE BIT.
           02  V3 PIC N(2).
       01  L PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION BYTE-LENGTH (G) TO L
           DISPLAY L
           STOP RUN.
