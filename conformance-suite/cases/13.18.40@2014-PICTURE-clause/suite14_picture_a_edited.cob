      *>--- conformance-case
      *> id: suite14_picture_a_edited
      *> rules: [2014-GR-13.18.40.3-7]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> §2014:13.18.40.3 GR7: "To define an item as
      *> alphanumeric-edited, character-string-1 shall include" at
      *> least one symbol A or X, and at least one of B, 0 and /.
      *> AA/A0A has the symbol A alone and XXBXX the symbol X
      *> alone, and both items are edited by the MOVE statement.
      *> A compiler that takes AA/A0A as an alphabetic item refuses
      *> it, or moves the characters without the insertions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14PAE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E1 PIC AA/A0A.
       01  E2 PIC XXBXX.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCD" TO E1 E2
           DISPLAY "[" E1 "]"
           DISPLAY "[" E2 "]"
           STOP RUN.
