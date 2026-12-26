      *>--- conformance-case
      *> id: suite23_editing_phrase_for_positive
      *> rules: [GR-13.18.40.5-5, SR-13.18.40.3-12]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.5 rule 5 and Table 8: an editing character
      *> of the POSITIVE phrase gives literal-3 for a positive or
      *> zero value and as many spaces for a negative one, and one
      *> of the NEGATIVE phrase gives literal-2 for a negative
      *> value and as many spaces for the others. A compiler that
      *> inserts nothing for the other sign, or one space, moves
      *> the digits to the left.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23EPP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P PIC L999 
              EDITING L FOR POSITIVE IS "CREDIT".
       01  N PIC L999 
              EDITING L FOR NEGATIVE IS "DEBIT".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 5 TO P N
           DISPLAY "[" P "][" N "]"
           MOVE 0 TO P N
           DISPLAY "[" P "][" N "]"
           MOVE -5 TO P N
           DISPLAY "[" P "][" N "]"
           STOP RUN.
