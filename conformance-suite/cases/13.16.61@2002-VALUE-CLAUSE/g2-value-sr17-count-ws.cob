      *>--- conformance-case
      *> id: g2-value-sr17-count-ws
      *> rules: [2002-SR-13.16.61.2-17, 2014-SR-13.18.63.2-18,
      *>    SR-13.18.63.3-21]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2-value-sr17-count-ws-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR21: "If the TO phrase is specified, there shall
      *> be one subscript-2 specified for each OCCURS clause for the
      *> subject of the entry or superordinate to that entry ... Each
      *> instance of subscript-2 shall not exceed the maximum number of
      *> occurrences ... The specification of subscript-2 in one TO phrase
      *> shall be such that the table element associated with subscript-2
      *> is the same occurrence or a successive occurrence of the table
      *> element associated with the corresponding subscript-1."
      *> (§2002:13.16.61.2 SR17 and §2014:13.18.63.2 SR18 say the same.)
      *> This leg: one subscript-2 for two OCCURS clauses.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2V17F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T2.
           05 R OCCURS 3.
<<            10 C PIC X OCCURS 2 VALUE "A" FROM (1 1) TO (2).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
