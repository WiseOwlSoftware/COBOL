      *>--- conformance-case
      *> id: fn85-function-as-a-string-receiver
      *> rules: [1989-GR-A.2.3-p1, 1985-SR-IV.4.3.8.3.3-3]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the receiving operand of the STRING statement is
      *>    visibly a function"}
      *> control: fn85-string-into-a-data-item
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1989:A.2.3: "Data item functions are treated as elementary
      *> data items and can not be receiving operands." The function in
      *> the INTO phrase of the marked line is alphanumeric, so only
      *> that rule is broken. A compiler that looks for a function as a
      *> receiving operand in the MOVE statement alone accepts the line
      *> and stores into a temporary item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85FI15.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-D     PIC X(3) VALUE "xyz".
       PROCEDURE DIVISION.
       P-1.
           STRING "abc" DELIMITED BY SIZE
<<             INTO FUNCTION UPPER-CASE (WS-D)
           DISPLAY "WS-D " WS-D
           STOP RUN.
