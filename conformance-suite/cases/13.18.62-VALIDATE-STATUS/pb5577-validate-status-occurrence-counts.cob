      *>--- conformance-case
      *> id: pb5577-validate-status-occurrence-counts
      *> rules: [SR-13.18.62.3-7, 2014-SR-13.18.62.2-7,
      *>    2002-SR-13.16.60.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb5577-validate-status-occurrence-counts-control
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.62.3 SR7 (§2014:13.18.62.2 SR7, §2002:13.16.60.2
      *> SR6): "the number of occurrences specified in the
      *> corresponding OCCURS clauses shall be equal."
      *> T occurs 3 times and the subject M 4 times. A compiler that
      *> refuses only a subject with fewer occurrences accepts it.
      *> (kb/Work PB5577)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSCOUNTS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  T PIC 9 OCCURS 3.
       01  ST.
           05  M PIC X OCCURS 4
<<            VALIDATE-STATUS "E" WHEN ERROR FOR T.
       PROCEDURE DIVISION.
       MAIN-P.
           VALIDATE REC
           DISPLAY "OK"
           STOP RUN.
