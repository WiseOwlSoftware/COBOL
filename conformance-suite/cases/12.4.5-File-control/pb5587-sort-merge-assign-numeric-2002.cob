      *>--- conformance-case
      *> id: pb5587-sort-merge-assign-numeric-2002
      *> rules: [SR-12.4.5.2-4, 2014-SR-12.4.4.2-4, 2002-SR-12.3.4.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: r85-sort-file-in-two-entries-control
      *> source-format: fixed
      *>---
      *> kb/Work PB5587. §2023:12.4.5.2 SR4 (§2014:12.4.4.2 SR4 and
      *> §2002:12.3.4.2 SR4 the same), under ALL FORMATS: "Literal-1
      *> shall be an alphanumeric literal". The literal of this
      *> sort-merge entry is numeric. At 85 the rule is not stated of a
      *> sort or merge file
      *> (pb5587-sort-merge-assign-figurative-and-list).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5587NUM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
<<         SELECT SF1 ASSIGN TO 123.
       DATA DIVISION.
       FILE SECTION.
       SD  SF1.
       01  SREC1 PIC X(3).
       PROCEDURE DIVISION.
       M-1.
           STOP RUN.
