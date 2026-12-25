      *>--- conformance-case
      *> id: redefines-in-record-of-format-file
      *> rules: [SR-13.18.44.3-3, 2014-SR-13.18.44.2-3,
      *>    2002-SR-13.16.42.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: format_file_record_without_redefines
      *> requires: [A.4.8]
      *> source-format: fixed
      *>---
      *> §2023:13.18.44.3 SR3: "This clause shall not be specified in
      *> level 1 entries in the file section or in any entry
      *> subordinate to a file description entry that contains a FORMAT
      *> clause."
      *> The REDEFINES clause is written below a record of a file whose
      *> FD has a FORMAT clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5R004.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "c5r004.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F FORMAT CHARACTER DATA
           RECORD IS VARYING IN SIZE FROM 1 TO 4 CHARACTERS.
       01  R.
           05  A PIC X(2).
<<         05  B REDEFINES A PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
