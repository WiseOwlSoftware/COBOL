      *>--- conformance-case
      *> id: suite14_picture_a_edited
      *> rules: [2014-GR-13.18.40.3-7, 2002-GR-13.16.38.3-7]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2014:13.18.40.3 GR7: "To define an item as
      *> alphanumeric-edited, character-string-1 shall include" at
      *> least one symbol A or X, and at least one of B, 0 and /.
      *> AA/A0A has the symbol A alone and XXBXX the symbol X
      *> alone, and both items are edited by the MOVE statement.
      *> AAAB has the symbol A and B alone, which made an alphabetic
      *> item of older standards: the fourth character of ABCD is
      *> replaced by the space inserted.
      *> A compiler that takes AA/A0A or AAAB as an alphabetic item
      *> refuses it, or moves the characters without the insertions.
      *> §2002:13.16.38.3 GR7 is the same rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14PAE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E1 PIC AA/A0A.
       01  E2 PIC XXBXX.
       01  E3 PIC AAAB.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCD" TO E1 E2 E3
           DISPLAY "[" E1 "]"
           DISPLAY "[" E2 "]"
           DISPLAY "[" E3 "]"
           STOP RUN.
