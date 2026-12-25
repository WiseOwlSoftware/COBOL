*>--- conformance-case
*> id: pb505-table-value-subscript-count
*> rules: [2002-SR-13.16.61.2-16, 2014-SR-13.18.63.2-17,
*>    SR-13.18.63.3-20]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb505-table-value-subscript-count-ok
*> source-format: free
*>---
      *> §2023:13.18.63.3 SR20: "In one FROM phrase, there shall be one
      *> subscript-1 specified for each OCCURS clause for the subject of
      *> the entry or superordinate to that entry ... Each instance of
      *> subscript-1 shall not exceed the maximum number of occurrences
      *> specified in the OCCURS clause associated with that instance."
      *> (§2002:13.16.61.2 SR16 and §2014:13.18.63.2 SR17 say the same.)
      *> This leg: one subscript-1 for two OCCURS clauses.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB505N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
           05 R OCCURS 2.
               10 C PIC X OCCURS 3 VALUE "A" FROM (1). *> <<
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "DONE"
           STOP RUN.
