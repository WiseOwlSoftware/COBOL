      *>--- conformance-case
      *> id: pb4711-concat-boolean-expression
      *> rules: [AR-15.18.3-1]
      *> flag: {kind: syntax, at: {from: 2023},
      *>    why: "SR8 of the function-identifier sends to it"}
      *> control: pb4711-concat-boolean-expression-control
      *> source-format: fixed
      *>---
      *> §2023:15.18.3 AR1: "Argument-1 and argument-2 shall be data
      *> items or literals of class alphabetic, alphanumeric, boolean,
      *> numeric or national." B1 B-AND B0 is a boolean expression
      *> (§2023:8.8.2), of a class the rule lists and neither a data
      *> item nor a literal. Fails if the class of the argument alone
      *> is looked at. (kb/Work PB4711)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGCONCATBOOLEXPR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1 USAGE DISPLAY VALUE B"1".
       01 B0 PIC 1 USAGE DISPLAY VALUE B"0".
       01 T PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
<<         MOVE FUNCTION CONCAT("ab" B1 B-AND B0) TO T
           DISPLAY T
           STOP RUN.
