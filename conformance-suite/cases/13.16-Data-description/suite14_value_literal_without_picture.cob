      *>--- conformance-case
      *> id: suite14_value_literal_without_picture
      *> rules: [2014-SR-13.16.2-9, SR-13.16.3-9]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:13.16.2 SR9 (§2023:13.16.3 SR9): the literal "ABC"
      *> implies PICTURE X(3), so the item keeps three characters
      *> of "WXYZ". An item of one character gives [W], and one
      *> that takes the length of what is moved to it gives [WXYZ].
      *> The control of
      *> suite14-value-zero-length-literal-without-picture.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14VLP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "[" W "]"
           MOVE "WXYZ" TO W
           DISPLAY "[" W "]"
           STOP RUN.
