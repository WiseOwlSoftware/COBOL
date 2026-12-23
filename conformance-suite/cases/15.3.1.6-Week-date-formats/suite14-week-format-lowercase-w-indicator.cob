      *>--- conformance-case
      *> id: suite14-week-format-lowercase-w-indicator
      *> rules: [2014-GR-15.3.1.1.5-p1, GR-15.3.1.6-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.3.1.1.5 p1: "an uppercase 'W' character; two lowercase
      *> 'w' characters representing the week-of-year subfield"
      *> The format writes the week indicator as a lowercase w. A
      *> compiler that accepts the program fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WL4PFP6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(40).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION FORMATTED-DATE("YYYYwwwD" 100000)
               TO T
           STOP RUN.
