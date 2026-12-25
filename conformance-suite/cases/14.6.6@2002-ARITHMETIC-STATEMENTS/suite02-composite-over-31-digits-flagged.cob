      *>--- conformance-case
      *> id: suite02-composite-over-31-digits-flagged
      *> rules: [2002-SR-14.6.6-2, 2002-SR-14.8.25.2-4]
      *> flag: {kind: syntax, at: [2002]}
      *> control: suite02-composite-over-31-digits-control
      *> source-format: fixed
      *>---
      *> §2002:14.6.6 SR2a: "When none of the operands is an intrinsic
      *> function or a data item described with usage binary-char,
      *> binary-short, binary-long, binary-double, float-short, float-
      *> long, or float-extended, the composite of operands shall not
      *> contain more than 31 digits."
      *> The line whose sequence number area reads << is the one
      *> violation at 2002, the MULTIPLY statement whose operands
      *> superimpose to 36 digits; it is legal at 85, where the same
      *> program is the 85 test of that rule. Its control
      *> suite02-composite-over-31-digits-control is the program with
      *> F18 of 13 fractional digits, so the composite holds 31 digits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW3CMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F18 PIC V9(18).
       01  R18 PIC 9(18).
       PROCEDURE DIVISION.
       P0.
           DISPLAY "MAIN".
           STOP RUN.
       P1.
<<         MULTIPLY F18 BY R18.
