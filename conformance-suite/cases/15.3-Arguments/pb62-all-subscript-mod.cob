      *>--- conformance-case
      *> id: pb62-all-subscript-mod
      *> rules: [AR-15.3-p6, 2014-AR-15.3-p6, 2002-AR-15.2-p4,
      *>    1989-AR-A.2.2-p4, AR-15.3-14]
      *> flag: {kind: syntax, at: {from: 85},
      *>    why: "The argument rule states the number, class, category or
      *>    type of an argument, and SR8 of the function-identifier sends
      *>    to it"}
      *> control: pb62-subscript-mod-control
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §2023:15.3 p6: "When the definition of a function permits an
      *> argument to be repeated a variable number of times, a table may
      *> be referenced by specifying the data-name and any qualifiers
      *> that identify the table, followed immediately by subscripting
      *> where one or more of the subscripts is the word ALL." MOD has
      *> two arguments and repeats none. The table has one element, so a
      *> compiler that expands ALL for every function counts two
      *> arguments, accepts the line and fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB62MODA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC S9(4) OCCURS 1 TIMES.
       01 B PIC 9 VALUE 5.
       01 R PIC Z9.
       PROCEDURE DIVISION.
       P-MAIN.
           MOVE 11 TO E (1).
<<         COMPUTE R = FUNCTION MOD (E (ALL) B).
           DISPLAY R.
           STOP RUN.
