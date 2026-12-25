      *>--- conformance-case
      *> id: l1c17-paren-unclosed
      *> rules: [SR-8.3.5-4, 2014-SR-8.3.2-4, 2014-SR-8.8.1.1-5,
      *>    GR-8.8.1.2-5]
      *> flag: {kind: syntax, at: {from: 2014}, why: "the
      *>    parentheses of an expression are read in the text"}
      *> control: paren_closed_control
      *> source-format: fixed
      *>---
      *> ISO §2023:8.3.5 SR4 — an unclosed left parenthesis
      *> "Except in pseudo-text, parentheses may appear only in
      *>  balanced pairs of left and right parentheses delimiting
      *>  subscripts, a list of function or method arguments, a
      *>  reference modifier, arithmetic or boolean expressions, or
      *>  conditions."
      *> cite.py --check 8.3.5 "Except in pseudo-text, parentheses may
      *>   appear only in balanced pairs of left and right parentheses
      *>   delimiting subscripts, a list of function or method
      *>   arguments, a reference modifier, arithmetic or boolean
      *>   expressions, or conditions." -> OK §2023:8.3.5 SR4
      *> The arithmetic expression opens a parenthesis that is never
      *> closed: not a balanced pair.  Pure-syntax rule, so the generic
      *> parse code is the diagnostic.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C17H1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N-A PIC 999.
       01 N-B PIC 999 VALUE 4.
       01 W-S PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
       MAIN.
<<         COMPUTE N-A = (N-B + 1.
           STOP RUN.
