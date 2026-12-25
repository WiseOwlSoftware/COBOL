      *>--- conformance-case
      *> id: c13d-occurs-depending-in-constant-record
      *> rules: [SR-13.18.38.3-19, 2014-SR-13.18.38.2-19,
      *>     SR-13.18.38.3-23]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: c13d-occurs-depending-in-constant-record-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR19: a format 2 OCCURS clause shall not be
      *> specified under an entry with the CONSTANT RECORD clause, and
      *> SR23 forbids a DEPENDING phrase there. The marked entry is an
      *> occurs-depending table under a constant record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D420.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  C CONSTANT RECORD.
<<         05 T PIC X OCCURS 1 TO 3 DEPENDING ON N VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
