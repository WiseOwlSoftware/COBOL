      *>--- conformance-case
      *> id: select-when-format-variable-a-group
      *> rules: [2002-SR-13.16.49.2-5, 2014-SR-13.18.51.2-5,
      *>    SR-13.18.51.3-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: select-when-format-variable-elementary
      *> requires: [A.4.8]
      *> source-format: fixed
      *>---
      *> §2023:13.18.51.3 SR5: "If a FORMAT clause is specified for the file
      *> description entry, the conditional variable associated with
      *> condition-name-1 shall be the first elementary data item in the
      *> record description entry."
      *> F-A-KEY stands at the start of the record, but it is a group item.
      *> Fails if only the position of the conditional variable is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWGROUP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "SWGROUP.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F FORMAT CHARACTER DATA
           RECORD IS VARYING FROM 1 TO 5 CHARACTERS.
<<     01  F-A SELECT WHEN F-IS-A.
           05  F-A-KEY.
               88  F-IS-A VALUE "AA".
               10  F-A-1 PIC X.
               10  F-A-2 PIC X.
       01  F-B SELECT WHEN OTHER.
           05  F-B-TXT PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
