      *>--- conformance-case
      *> id: user-word-character-outside-repertoire
      *> rules: [SR-8.3.2.1-p1]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: user-word-repertoire-refusal-control
      *> requires: [A.4.6]
      *> source-format: fixed
      *>---
      *> ISO 8.3.2.1 and B.1: "This annex presents the repertoire of characters
      *> permitted in user-defined words." The marked line declares a
      *> data-name holding EURO SIGN (U+20AC), which is no identifier
      *> character of UAX #31 and neither of the two characters the
      *> annex adds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4B1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 A€C PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
