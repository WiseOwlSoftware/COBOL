      *>--- conformance-case
      *> id: pb398-range-alphabet-numeric-operands
      *> rules: [2002-SR-14.8.12.2-3, 2014-SR-14.9.12.2-3,
      *>    SR-14.9.13.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb398-range-alphabet-numeric-operands-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.13.3 (§2014:14.9.12.2, §2002:14.8.12.2) SR3:
      *> "Alphabet-name-1 may be specified only when the literals or
      *> identifiers specified in the THROUGH phrase are of class
      *> alphabetic, alphanumeric, or national." These literals are
      *> numeric. The control has no alphabet-name. Fails if the class
      *> of identifiers alone is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB398NEG3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS "ZYXWVUTSRQPONMLKJIHGFEDCBA".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC S9(3) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
<<         EVALUATE WS-N WHEN 1 THRU 9 IN AL DISPLAY "IN"
               WHEN OTHER DISPLAY "OUT"
           END-EVALUATE
           STOP RUN.
