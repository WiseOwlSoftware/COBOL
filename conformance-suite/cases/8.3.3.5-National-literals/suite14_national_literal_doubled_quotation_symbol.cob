      *>--- conformance-case
      *> id: suite14_national_literal_doubled_quotation_symbol
      *> rules: [SR-8.3.3.5.3-3, 2002-SR-8.3.1.2.4.2-3,
      *>    2014-SR-8.3.1.2.4.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:8.3.1.2.4.2 SR3: "Two contiguous quotation symbol
      *> characters matching the quotation symbol used in the opening
      *> delimiter represent a single occurrence of that quotation
      *> symbol character in the content of the literal."
      *> The doubled symbol of the opening delimiter is one character
      *> of the content, so the item of three characters holds A, the
      *> symbol and B. The other symbol is written once and stands for
      *> itself; written twice it is two characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14NQDBL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N3 PIC N(3).
       01 N4 PIC N(4).
       01 QUOTATION-MARK PIC N VALUE N'"'.
       01 APOSTROPHE PIC N VALUE N"'".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE N"A""B" TO N3
           IF N3 (1:1) = N"A" AND N3 (2:1) = QUOTATION-MARK
               AND N3 (3:1) = N"B"
               DISPLAY "DOUBLED QUOTATION MARK IS ONE"
           ELSE DISPLAY "DOUBLED QUOTATION MARK IS NOT ONE" END-IF
           MOVE N'A''B' TO N3
           IF N3 (1:1) = N"A" AND N3 (2:1) = APOSTROPHE
               AND N3 (3:1) = N"B"
               DISPLAY "DOUBLED APOSTROPHE IS ONE"
           ELSE DISPLAY "DOUBLED APOSTROPHE IS NOT ONE" END-IF
           MOVE N"A''B" TO N4
           IF N4 (2:1) = APOSTROPHE AND N4 (3:1) = APOSTROPHE
               AND N4 (4:1) = N"B"
               DISPLAY "THE OTHER SYMBOL IS KEPT"
           ELSE DISPLAY "THE OTHER SYMBOL IS NOT KEPT" END-IF
           STOP RUN.
