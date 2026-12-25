      *>--- conformance-case
      *> id: picture-floating-plus-stops-before-the-nine
      *> rules: [2002-GR-13.16.38.4-6, 2014-GR-13.18.40.4-6,
      *>    GR-13.18.40.5-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.4 rule 6a: the floating character is placed
      *> "immediately preceding whichever of the following is
      *> encountered first": the first non-zero numeric character, "the
      *> first character position for which no floating insertion
      *> editing is specified" or the decimal point position.
      *> The value is 0, so no non-zero character comes first. The
      *> symbol 9 is the first position without floating insertion: it
      *> keeps its 0, and the sign stands directly before it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICFLSTP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC ++++9.
       01  B PIC $$$99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 0 TO A B
           DISPLAY "[" A "] [" B "]"
           STOP RUN.
