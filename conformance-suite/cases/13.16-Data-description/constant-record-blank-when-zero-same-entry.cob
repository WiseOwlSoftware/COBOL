      *>--- conformance-case
      *> id: constant-record-blank-when-zero-same-entry
      *> rules: [SR-13.16.3-13, 2014-SR-13.16.2-13]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control:
      *>    constant-record-blank-when-zero-same-entry-control
      *> source-format: fixed
      *>---
      *> §2023:13.16.3 SR13 (§2014:13.16.2 SR13): the BLANK WHEN ZERO
      *> clause and others "shall not be specified in the same data
      *> description entry with the CONSTANT RECORD clause, or in any
      *> data description entry subordinate to" one that has it. Here
      *> the two clauses stand in one entry, of an elementary item.
      *> Fails if only the subordinate entries are checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRBZS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  C CONSTANT RECORD PIC 9(3) BLANK WHEN ZERO.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
