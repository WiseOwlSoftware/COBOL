      *>--- conformance-case
      *> id: value-one-of-several-literals-not-numeric
      *> rules: [2002-SR-13.16.61.2-2, 2014-SR-13.18.63.2-2,
      *>    SR-13.18.63.3-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: value-one-of-several-literals-not-numeric-control
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.2 SR2 (§2014:13.18.63.2 SR2, §2023:13.18.63.3
      *> SR2): "If the category of the subject of the entry is numeric,
      *> all literals in the VALUE clause shall be numeric". The second
      *> of the three literals is alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALMIX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
<<         05  E PIC 9 OCCURS 3 VALUES ARE 1 "A" 3 FROM (1).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
