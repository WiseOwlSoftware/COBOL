      *>--- conformance-case
      *> id: suite14-trim-leading-and-trailing
      *> rules: [2014-FMT-15.89.1, FMT-15.96.2]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: suite14_trim_formats
      *> source-format: fixed
      *>---
      *> LEADING and TRAILING are the two alternatives of one bracket,
      *> and both are written.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W10NEBD6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(7) VALUE "  a b  ".
       01 T PIC X(9).
       PROCEDURE DIVISION.
       MAIN-P.
<<         MOVE FUNCTION TRIM(X LEADING TRAILING) TO T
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
