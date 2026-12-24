      *>--- conformance-case
      *> id: pb206-group-value-numeric-literal
      *> rules: [SR-13.18.63.3-4, SR-13.18.63.3-13,
      *>    2014-SR-13.18.63.2-12, 2002-SR-13.16.61.2-11]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb206-group-value-numeric-literal-ok
      *> source-format: fixed
      *>---
      * §2023:13.18.63.3 SR13: "If the VALUE clause is specified at the
      * group level, literal-1 shall be of the same category as the group
      * item or shall be a figurative constant that is permitted in a MOVE
      * statement to a receiving item of that category. The VALUE clause
      * shall not be specified at subordinate levels within this group."
      * (§2002:13.16.61.2 SR11 and §2014:13.18.63.2 SR12 say the same.)
      * This leg: a numeric literal as the value of an alphanumeric group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB206N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 GN VALUE 1234.
          05 N1 PIC X(2).
          05 N2 PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "DONE"
           STOP RUN.
