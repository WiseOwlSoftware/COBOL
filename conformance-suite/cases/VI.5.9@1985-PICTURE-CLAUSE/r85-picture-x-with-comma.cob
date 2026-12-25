      *>--- conformance-case
      *> id: r85-picture-x-with-comma
      *> rules: [1985-SR-VI.5.9.3-2, 1985-SR-VI.5.9.6-p1]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-picture-x-with-comma-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.9.3 SR2: "A character-string consists of certain
      *> allowable combinations of characters in the COBOL character
      *> set used as symbols."
      *> §1985:VI.5.9.6: an X in the precedence chart "indicates that
      *> the symbol(s) at the top of the column may precede (but not
      *> necessarily immediately), in a given character-string, the
      *> symbol(s) at the left of the row."
      *> The chart has no X where X follows a comma, and none where a
      *> comma follows X.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85XCOM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  W PIC XX,XX.
       PROCEDURE DIVISION.
       P1.
           MOVE "ABCD" TO W.
           DISPLAY "[" W "]".
           STOP RUN.
