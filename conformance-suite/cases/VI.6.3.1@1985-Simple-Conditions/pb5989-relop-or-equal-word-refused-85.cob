      *>--- conformance-case
      *> id: pb5989-relop-or-equal-word-refused-85
      *> rules: [1985-SR-VI.6.3.1.1-p4]
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5989-relop-or-equal-word-refused-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.1.1: "A space must precede and follow each
      *> reserved word comprising the relational operator." TO is the
      *> last word of the operator GREATER THAN OR EQUAL TO; a left
      *> parenthesis follows it at once.
      *> Fails if only the first word of an operator is held to the
      *> rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB89RLO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(3) VALUE 5.
       01  M PIC 9(3) VALUE 2.
       PROCEDURE DIVISION.
       P1.
<<         IF N GREATER THAN OR EQUAL TO(M)
               DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
