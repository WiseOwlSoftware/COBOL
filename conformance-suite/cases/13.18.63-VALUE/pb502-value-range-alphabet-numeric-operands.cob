*>--- conformance-case
*> id: pb502-value-range-alphabet-numeric-operands
*> rules: [GR-13.18.63.4-18, SR-13.18.63.3-31, 2014-SR-13.18.63.2-26,
*>    2002-SR-13.16.61.2-23]
*> flag: {kind: syntax, at: {from: 2002}, why: "The general rule restates what the syntax rule requires of alphabet-name-1"}
*> control: pb502-value-range-alphabet-numeric-operands-ok
*> source-format: free
*>---
      *> §2023:13.18.63.3 SR31: "Alphabet-name-1 may be specified only when
      *> the literals specified in the THROUGH phrase are of class
      *> alphanumeric or national. If literal-2 and literal-3 or literal-5
      *> and literal-6 are of class national, alphabet-name-1 shall
      *> reference an alphabet that defines a national collating sequence;
      *> otherwise, alphabet-name-1 shall reference an alphabet that
      *> defines an alphanumeric collating sequence." (§2002:13.16.61.2
      *> SR23 and §2014:13.18.63.2 SR26 say the same.)
      *> This leg: the literals of the THROUGH phrase are numeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB502NEG2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS "ZYXWVUTSRQPONMLKJIHGFEDCBA".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 3.
           88 N-RANGE VALUE 1 THRU 9 IN AL. *> <<
       PROCEDURE DIVISION.
       MAIN-P.
           IF N-RANGE DISPLAY "IN" ELSE DISPLAY "OUT" END-IF
           STOP RUN.
