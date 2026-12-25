      *>--- conformance-case
      *> id: reserved-word-purge-85
      *> rules: [1985-SR-IV.8-T2]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: words-near-reserved-words-2-85
      *>---
      *> §1985:IV.4.2.2.1.3 p1: "must not appear in the programs as
      *> user-defined words or system-names"
      *> PURGE stands in the second table of §1985:IV.8. The marked line
      *> writes it as a data-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSVW2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  POSITION-X PIC X VALUE "A".
       01  PRINTING-X PIC X VALUE "A".
<<     01  PURGE PIC X VALUE "A".
       01  SEPARATE-X PIC X VALUE "A".
       01  SORT-MERGE-X PIC X VALUE "A".
       01  SUPPRESS-X PIC X VALUE "A".
       01  WORDS-X PIC X VALUE "A".
       01  ZEROES-X PIC X VALUE "A".
       PROCEDURE DIVISION.
       P-1.
           DISPLAY "EIGHT NAMES".
           STOP RUN.
