*>--- conformance-case
*> id: pb124-char-scaled-additive
*> rules: [AR-15.3-6, 2014-AR-15.3-5, 2002-AR-15.2-5]
*> flag: {kind: syntax, at: {from: 2002},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: pb124-char-integer-additive
*> source-format: free
*>---
*> §2023:15.3 (type 6, integer; §2014:15.3, §2002:15.2): "An arithmetic
*> expression that will always result in an integer value". S has one
*> decimal place, so S + 1 is no integer for nine of ten values of S (it
*> is 2.5 here). A compiler that refuses only a literal with a decimal
*> point accepts the marked line. The shapes whose fractions cancel, S - S
*> and S * 10, stay legal (pb124_always_integral_zoo).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB124NG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS AB.
       SPECIAL-NAMES.
           ALPHABET AB IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9(4) VALUE 65.
       01 S PIC 9V9 VALUE 1.5.
       01 RS PIC X(1).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION CHAR(S + 1) TO RS *> <<
           DISPLAY "CHAR " RS
           STOP RUN.
