      *>--- conformance-case
      *> id: picture-editing-for-no-digit-position
      *> rules: [SR-13.18.40.3-14]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: picture-editing-for-no-digit-position-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR14: "For data items of category numeric, and
      *> for fixed-point data items of category numeric-edited, the
      *> number of digit positions described by character-string-1 shall
      *> range from 1 through 31."
      *> The FOR phrase is for numeric and numeric-edited items (SR12),
      *> and the character-string is the extended editing sign control
      *> symbol L alone, which is no digit position.
      *> A compiler that checks the upper limit only takes it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICFORND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A PIC L EDITING L FOR NEGATIVE IS "-".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE -5 TO A.
           DISPLAY "[" A "]".
           STOP RUN.
