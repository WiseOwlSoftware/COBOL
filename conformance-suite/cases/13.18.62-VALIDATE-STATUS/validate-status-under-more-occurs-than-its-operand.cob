      *>--- conformance-case
      *> id: validate-status-under-more-occurs-than-its-operand
      *> rules: [SR-13.18.62.3-7, 2014-SR-13.18.62.2-7,
      *>    2002-SR-13.16.60.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb5577-validate-status-occurrence-counts-control
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.62.3 SR7 (§2014:13.18.62.2 SR7, §2002:13.16.60.2
      *> SR6): identifier-2 and the subject "shall both be subject to
      *> the same number of OCCURS clauses".
      *> T is subject to one OCCURS clause and the subject M to two. A
      *> compiler that refuses only a subject with fewer OCCURS clauses
      *> accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSMORE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  T PIC 9 OCCURS 3.
       01  ST.
           05  SR OCCURS 2.
            10  M PIC X OCCURS 3
<<            VALIDATE-STATUS "E" WHEN ERROR FOR T.
       PROCEDURE DIVISION.
       MAIN-P.
           VALIDATE REC
           DISPLAY "OK"
           STOP RUN.
