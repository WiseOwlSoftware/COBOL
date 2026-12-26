      *>--- conformance-case
      *> id: constant-record-inner-group-blank-when-zero
      *> rules: [2014-SR-13.16.2-13, SR-13.16.3-13]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: constant-record-inner-group-blank-when-zero-control
      *> source-format: fixed
      *>---
      *> §2014:13.16.2 SR13 (§2023:13.16.3 SR13): BLANK WHEN ZERO is
      *> one of the clauses that shall not be specified "in any data
      *> description entry subordinate to a data description entry with
      *> the CONSTANT RECORD clause." X is subordinate to G, which is
      *> subordinate to the constant record C.
      *> Fails if the entries directly below the constant record alone
      *> are checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRINNER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C CONSTANT RECORD.
          05 G.
<<           10 X PIC 9 BLANK WHEN ZERO.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
