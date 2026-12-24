      *>--- conformance-case
      *> id: suite14-trim-no-argument
      *> rules: [2014-FMT-15.89.1, FMT-15.96.2]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: suite14_trim_formats
      *> source-format: fixed
      *>---
      *> §2014:15.3 p1: "The definition of a function specifies the
      *> number of arguments required, which may be zero, one, or more."
      *> TRIM is written without its argument.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1IG5YH5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(7) VALUE "  a b  ".
       01 T PIC X(9).
       PROCEDURE DIVISION.
       MAIN-P.
<<         MOVE FUNCTION TRIM TO T
           DISPLAY "[" T "]"
           MOVE SPACES TO T
           STRING "[" FUNCTION TRIM(X LEADING) "]"
               DELIMITED BY SIZE INTO T
           DISPLAY T
           MOVE SPACES TO T
           STRING "[" FUNCTION TRIM(X TRAILING) "]"
               DELIMITED BY SIZE INTO T
           DISPLAY T
           STOP RUN.
