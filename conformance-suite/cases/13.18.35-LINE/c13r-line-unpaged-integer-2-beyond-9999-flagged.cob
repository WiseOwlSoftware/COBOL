      *>--- conformance-case
      *> id: c13r-line-unpaged-integer-2-beyond-9999-flagged
      *> rules: [2002-SR-13.16.33.2-3, 2014-SR-13.18.35.2-3,
      *>     SR-13.18.35.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13r-line-clause-unpaged-legal
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.35.3 SR3 "Neither integer-1 nor integer-2 shall
      *> exceed the page limit, or 9999 if the report is not divided into
      *> pages."
      *> Integer-2 is 10000 in a report without a PAGE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RLN31.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "c13rlnu.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       REPORT SECTION.
       RD  R1.
       01  D1 TYPE DE.
<<         03  LINE PLUS 10000.
               05  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
