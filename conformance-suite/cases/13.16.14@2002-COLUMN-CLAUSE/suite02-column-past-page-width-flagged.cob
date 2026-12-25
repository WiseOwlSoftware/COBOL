      *>--- conformance-case
      *> id: suite02-column-past-page-width-flagged
      *> rules: [2002-SR-13.16.14.2-6, 2002-GR-13.16.37.3-5,
      *>    GR-13.18.39.4-5, 2014-GR-13.18.39.3-5, SR-13.18.14.3-6,
      *>    2014-SR-13.18.14.2-6]
      *> flag: {kind: syntax, at: {from: 2002}, why: "a column
      *>    number above 999 in a report description without a PAGE
      *>    clause is visible in the source text"}
      *> control: suite02-column-past-page-width-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.14.2 SR6: "Neither integer-1 nor integer-2 shall
      *> exceed the page width. (See 13.16.37, PAGE clause)"
      *> §2002:13.16.37.3 GR5: "If integer-2 is omitted, a value of 999
      *> is assumed for the page width."
      *> The line whose sequence number area reads << is the one
      *> violation at 2002, the COLUMN clause with column number 1000
      *> in a report description with no PAGE clause, whose page width
      *> is 999; it is legal at 85, where the same program is the 85
      *> test of that rule. Its control suite02-column-past-page-width-
      *> control is the program with the column number 997, whose three
      *> characters end at column 999.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW3COL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "TW3COL.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       REPORT SECTION.
       RD  R1.
       01  DET TYPE DETAIL LINE PLUS 1.
<<         05  COLUMN 1000 PIC X(3) VALUE "CCC".
       PROCEDURE DIVISION.
       P0.
           DISPLAY "MAIN".
           STOP RUN.
