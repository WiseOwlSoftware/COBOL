      *>--- conformance-case
      *> id: picture-float-of-plus-right-of-point
      *> rules: [SR-13.18.40.3-29, 2014-SR-13.18.40.2-27,
      *>     2002-SR-13.16.38.2-26, 1985-GR-VI.5.9.5-7]
      *> flag: {kind: syntax, at: {from: 85}, why: "the
      *>    character-string shows the violation"}
      *> control: c13r-picture-strings-legal
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR29: "For floating insertion, at least one
      *> insertion symbol shall be specified to the left of the decimal
      *> point position." Both symbols '+' stand after the decimal
      *> point. Fails if the check is made for the currency symbol
      *> alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICFRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F7 PIC +$$$9.
<<     01  F8 PIC .++.
       01  P2 PIC 99.9.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
