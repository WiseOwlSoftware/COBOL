      *>--- conformance-case
      *> id: suite02-clause-before-the-entry-name
      *> rules: [2002-SR-13.14.2-4]
      *> flag: {kind: syntax, at: [2002]}
      *> control: suite02_clauses_in_any_order
      *> source-format: fixed
      *>---
      *> §2002:13.14.2 SR4: "the entry-name clause shall
      *> immediately follow the level-number". The marked entry
      *> writes the PICTURE clause first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02CBN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A PIC X VALUE "A".
<<         05  PIC X B.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY G
           STOP RUN.
