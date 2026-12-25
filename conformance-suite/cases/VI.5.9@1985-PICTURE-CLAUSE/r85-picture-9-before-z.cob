      *>--- conformance-case
      *> id: r85-picture-9-before-z
      *> rules: [1985-SR-VI.5.9.6-p1]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-picture-9-before-z-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.9.6: an X in the precedence chart "indicates that
      *> the symbol(s) at the top of the column may precede (but not
      *> necessarily immediately), in a given character-string, the
      *> symbol(s) at the left of the row."
      *> The chart has no X where Z follows 9.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P859BEZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  W PIC 9Z9.
       PROCEDURE DIVISION.
       P1.
           MOVE 5 TO W.
           DISPLAY "[" W "]".
           STOP RUN.
