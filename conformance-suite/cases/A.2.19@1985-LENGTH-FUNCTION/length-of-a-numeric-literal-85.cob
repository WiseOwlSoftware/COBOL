      *>--- conformance-case
      *> id: length-of-a-numeric-literal-85
      *> rules: [1989-AR-A.2.19.3-1]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the argument rule states what the argument may be, and
      *>    the literal stands in the source"}
      *> control: length-of-a-numeric-literal-85-control
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1989:A.2.19.3 AR1: "Argument-1 may be a nonnumeric literal or
      *> a data item of any class or category." 5 is a numeric
      *> literal, which is neither. A compiler that takes the LENGTH
      *> of any literal accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LENNL85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-LEN  PIC 9.
       01  WS-LEN-X REDEFINES WS-LEN PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         COMPUTE WS-LEN = FUNCTION LENGTH (5).
           DISPLAY "LENGTH " WS-LEN-X.
           STOP RUN.
