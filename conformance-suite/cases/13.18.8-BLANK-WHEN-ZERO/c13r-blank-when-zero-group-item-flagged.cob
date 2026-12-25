      *>--- conformance-case
      *> id: c13r-blank-when-zero-group-item-flagged
      *> rules: [2014-SR-13.18.8.2-1, SR-13.18.8.3-1,
      *>    1985-SR-VI.5.4.3-1, 2002-SR-13.16.8.2-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13r-blank-when-zero-clause-legal
      *> source-format: fixed
      *>---
      *> §2023:13.18.8.3 SR1 "The BLANK WHEN ZERO clause may be specified
      *> only for an elementary item described by its picture
      *> character-string as category numeric-edited or as numeric
      *> without the picture symbol 'S'."
      *> G is a group item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RBZ01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  G BLANK WHEN ZERO.
           05 G1 PIC 9(3).
       01  X PIC 9(3) BLANK WHEN ZERO.
       01  U PIC 9(3) USAGE DISPLAY BLANK WHEN ZERO.
       01  H USAGE DISPLAY.
           05 H1 PIC 9(3) BLANK WHEN ZERO.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
