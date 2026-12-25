      *>--- conformance-case
      *> id: select-when-format-variable-not-first
      *> rules: [2002-SR-13.16.49.2-5, 2014-SR-13.18.51.2-5,
      *>    SR-13.18.51.3-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: select-when-format-variable-not-first-ok
      *> requires: [A.4.8]
      *> source-format: fixed
      *>---
      *> §2023:13.18.51.3 SR5 (§2002:13.16.49.2 SR5):
      *> with a FORMAT clause the conditional variable is the first elementary
      *> data item of the record description entry.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWFMT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "swfmt.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F FORMAT CHARACTER DATA
           RECORD IS VARYING FROM 1 TO 5 CHARACTERS.
<<     01  F-A SELECT WHEN F-IS-A.
           05  F-A-TXT PIC X.
           05  F-A-KEY PIC X.
               88  F-IS-A VALUE "A".
       01  F-B SELECT WHEN F-IS-B.
           05  F-B-TXT PIC X.
           05  F-B-KEY PIC X.
               88  F-IS-B VALUE "B".
           05  F-B-MORE PIC X(3).
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
