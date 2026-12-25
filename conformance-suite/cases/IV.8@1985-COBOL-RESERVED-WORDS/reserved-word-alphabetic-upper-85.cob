      *>--- conformance-case
      *> id: reserved-word-alphabetic-upper-85
      *> rules: [1985-SR-IV.8-T1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: words-near-reserved-words-1-85
      *>---
      *> §1985:IV.4.2.2.1.3 p1: "must not appear in the programs as
      *> user-defined words or system-names"
      *> ALPHABETIC-UPPER stands in the first table of §1985:IV.8. The
      *> marked line writes it as a data-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSVW1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  ALPHABETIC-UPPER PIC X VALUE "A".
       01  CLOCK-UNITS-X PIC X VALUE "A".
       01  CONTROLS-X PIC X VALUE "A".
       01  DETAIL-X PIC X VALUE "A".
       01  EGI-X PIC X VALUE "A".
       01  END-MULTIPLY-X PIC X VALUE "A".
       01  EVERY-X PIC X VALUE "A".
       01  FUNCTION-X PIC X VALUE "A".
       PROCEDURE DIVISION.
       P-1.
           DISPLAY "EIGHT NAMES".
           STOP RUN.
