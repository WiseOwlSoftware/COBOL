      *>--- conformance-case
      *> id: c13n2-content-group-numeric-literal
      *> rules: [SR-13.18.63.3-36, SR-13.18.63.3-13, SR-13.18.63.3-4,
      *>    2014-SR-13.18.63.2-4, 2002-SR-13.16.61.2-4,
      *>    2002-SR-13.16.61.2-11, 2014-SR-13.18.63.2-12]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13n2-content-group-numeric-literal-ok
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR36: "Syntax rules 10, 11, 13, 17, 26, 27, 28, 29,
      *> 30, and 31 above apply." (FORMAT 5)
      *> SR13: "If the VALUE clause is specified at the group level, literal-1
      *> shall be of the same category as the group item or shall be a
      *> figurative constant that is permitted in a MOVE statement to a
      *> receiving item of that category." SR4 (all formats): "If the item is of
      *> category alphabetic, alphanumeric, or alphanumeric-edited literals in
      *> the VALUE clause shall be alphanumeric literals." (§2002:13.16.61.2 SR4
      *> and §2014:13.18.63.2 SR4 say the latter.)
      *> This leg: a numeric literal in a content-validation entry of an
      *> alphanumeric group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13N2CGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 G.
<<           88 VALUE 12 INVALID.
             10 A      PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
