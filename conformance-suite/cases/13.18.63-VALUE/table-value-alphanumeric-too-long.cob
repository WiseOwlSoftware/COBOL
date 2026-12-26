      *>--- conformance-case
      *> id: table-value-alphanumeric-too-long
      *> rules: [SR-13.18.63.3-4, 2014-SR-13.18.63.2-4,
      *>    2002-SR-13.16.61.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: table-value-alphanumeric-literal
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR4 (all formats): "Alphanumeric literals in
      *> the VALUE clause of an elementary item shall not exceed the
      *> size indicated by an explicit PICTURE clause."
      *> Here format 2: the literal has three characters, an element
      *> of X two. Fails if the size is checked in format 1 alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TABVALL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
<<         05  X PIC X(2) OCCURS 2 VALUES "123" FROM (1).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY X (1) X (2)
           STOP RUN.
