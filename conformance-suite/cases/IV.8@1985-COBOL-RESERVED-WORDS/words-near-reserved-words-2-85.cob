      *>--- conformance-case
      *> id: words-near-reserved-words-2-85
      *> rules: [1985-SR-IV.8-T2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of the refusals of eight words of the second table
      *> of §1985:IV.8 as data-names: each data-name here begins with
      *> one of them and is in no table.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSVW2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  POSITION-X PIC X VALUE "A".
       01  PRINTING-X PIC X VALUE "A".
       01  PURGE-X PIC X VALUE "A".
       01  SEPARATE-X PIC X VALUE "A".
       01  SORT-MERGE-X PIC X VALUE "A".
       01  SUPPRESS-X PIC X VALUE "A".
       01  WORDS-X PIC X VALUE "A".
       01  ZEROES-X PIC X VALUE "A".
       PROCEDURE DIVISION.
       P-1.
           DISPLAY "EIGHT NAMES".
           STOP RUN.
