      *>--- conformance-case
      *> id: occurs-depending-deeper-in-constant-record
      *> rules: [SR-13.18.38.3-19, 2014-SR-13.18.38.2-19]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: occurs-depending-deeper-in-constant-record-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR19 (§2014:13.18.38.2 SR19): "A format 2
      *> OCCURS clause shall not be specified in any data item
      *> subordinate to a data item described with the CONSTANT RECORD
      *> clause."
      *> The group G stands between the entry with the CONSTANT RECORD
      *> clause and the table, which is subordinate to both.
      *> Fails if only the immediate group of the table is looked at.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ODODEEP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  C CONSTANT RECORD.
           05 G.
<<           10 T PIC X OCCURS 1 TO 3 DEPENDING ON N
                 VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY T (1) T (2)
           STOP RUN.
