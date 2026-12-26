      *>--- conformance-case
      *> id: table-value-boolean-too-long
      *> rules: [2002-SR-13.16.61.2-6, 2014-SR-13.18.63.2-6,
      *>    SR-13.18.63.3-10, SR-13.18.63.3-16]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: table-value-of-a-boolean-item-alphanumeric-ok
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.2 SR6 (formats 1, 2, 3 and 5): "Boolean literals
      *> in the VALUE clause of an elementary item shall not exceed the
      *> size indicated by an explicit PICTURE clause."
      *> §2014:13.18.63.2 SR6 says the same, as does §2023:13.18.63.3
      *> SR10, which SR16 applies to a table.
      *> Here format 2: the second literal has three boolean
      *> characters, an element of B two. Fails if the size is checked
      *> in format 1 alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TBVBL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
<<         05  B PIC 1(2) OCCURS 3 VALUES B"01" B"100" FROM (1).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
