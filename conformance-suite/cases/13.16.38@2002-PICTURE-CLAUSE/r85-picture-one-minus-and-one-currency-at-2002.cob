      *>--- conformance-case
      *> id: r85-picture-one-minus-and-one-currency-at-2002
      *> rules: [2002-SR-13.16.38.2-9, 2014-SR-13.18.40.2-8]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: r85-picture-one-minus-and-one-currency-control-at-2002
      *> source-format: fixed
      *>---
      *> §1985:VI.5.9.6 p2: "At least one of the symbols 'A', 'X', 'Z',
      *> '9', or '*' or at least two occurrences of one of the symbols
      *> '+', '-', or 'cs' must be present in a PICTURE
      *> character-string."
      *> The marked character-string has one - and one currency symbol:
      *> two symbols of the three, and no two occurrences of one.
      *> A compiler that counts the three together takes it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85MCS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  W PIC -$.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 7 TO W.
           DISPLAY "[" W "]".
           STOP RUN.
