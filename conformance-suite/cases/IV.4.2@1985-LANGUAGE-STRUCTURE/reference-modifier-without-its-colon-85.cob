      *>--- conformance-case
      *> id: reference-modifier-without-its-colon-85
      *> rules: [1985-SR-IV.4.2.1-7, SR-8.3.5-7, 2014-SR-8.3.2-7,
      *>    2002-SR-8.3.2-7]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: reference-modifier-without-its-colon-85-control
      *>---
      *> §1985:IV.4.2.1 SR7: "The punctuation character colon is a
      *> separator and is required when shown in the general formats."
      *> The reference modifier of the marked line has none, and W-S is
      *> no table, so (2 3) can be no pair of subscripts.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOCOLON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-S PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         DISPLAY W-S (2 3).
           STOP RUN.
