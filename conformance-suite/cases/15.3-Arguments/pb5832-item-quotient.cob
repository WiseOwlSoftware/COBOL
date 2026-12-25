      *>--- conformance-case
      *> id: pb5832-item-quotient
      *> rules: [AR-15.3-6, 2014-AR-15.3-5, 2002-AR-15.2-5]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "The argument rule states the number, class, category or
      *>    type of an argument, and SR8 of the function-identifier sends
      *>    to it"}
      *> control: item_quotient_control
      *> source-format: fixed
      *>---
      *> §2023:15.3 (§2014:15.3, §2002:15.2), integer: "An arithmetic
      *> expression that will always result in an integer value
      *> or an integer data item shall be specified". A and B are both
      *> integer items, but 7 / 2 is 3.5. A compiler that asks only
      *> whether an operand has decimal places accepts the marked line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5832I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A  PIC 9 VALUE 7.
       01  B  PIC 9 VALUE 2.
       01  R  PIC 9(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         COMPUTE R = FUNCTION MOD (A / B, 3).
           STOP RUN.
