      *>--- conformance-case
      *> id: suite02-relation-of-two-literals-flagged
      *> rules: [2002-SR-8.8.4.1.1-p5, 2014-SR-8.8.4.1.1-p6]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: suite02-relation-of-two-literals-control
      *> source-format: fixed
      *>---
      *> §2002:8.8.4.1.1: "A relation condition shall contain at least
      *> one reference to an operand that is not a literal."
      *> The line whose sequence number area reads << is the one
      *> violation at 2002, the relation condition that compares two
      *> numeric literals; it is legal at 85, where the same program is
      *> the 85 test of that rule. Its control suite02-relation-of-two-
      *> literals-control is the program with one operand a data item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW3RLT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-ONE PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "MAIN".
           STOP RUN.
       P1.
<<         IF 1 = 2 DISPLAY "NO".
