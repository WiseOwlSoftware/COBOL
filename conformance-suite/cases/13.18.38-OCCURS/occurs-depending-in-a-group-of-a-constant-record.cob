      *>--- conformance-case
      *> id: occurs-depending-in-a-group-of-a-constant-record
      *> rules: [SR-13.18.38.3-19, 2014-SR-13.18.38.2-19,
      *>     SR-13.18.38.3-23]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control:
      *>    occurs-depending-in-a-group-of-a-constant-record-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR19 and SR23 forbid the occurs-depending
      *> table and the DEPENDING phrase "in any data item subordinate to
      *> a data item described with the CONSTANT RECORD clause". The
      *> marked entry is subordinate to a group of the constant record.
      *> Fails if only the entries directly below the constant record
      *> are examined.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCDCG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  C CONSTANT RECORD.
           05 G.
<<            10 T PIC X OCCURS 1 TO 3 DEPENDING ON N VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
