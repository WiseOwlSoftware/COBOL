      *>--- conformance-case
      *> id: words-near-reserved-words-1-85
      *> rules: [1985-SR-IV.8-T1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of the refusals of eight words of the first table
      *> of §1985:IV.8 as data-names: each data-name here begins with
      *> one of them and is in no table.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSVW1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ALPHABETIC-UPPER-X PIC X VALUE "A".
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
