      *>--- conformance-case
      *> id: suite02-justified-without-column-flagged
      *> rules: [2002-SR-13.13.2-15]
      *> flag: {kind: syntax, at: [2002]}
      *> control: suite02-justified-without-column-control
      *> source-format: fixed
      *>---
      *> §2002:13.13.2 SR15: "If BLANK WHEN ZERO or JUSTIFIED is
      *> specified, a COLUMN clause shall also be specified."
      *> The line whose sequence number area reads << is the one
      *> violation at 2002, the report group entry that specifies
      *> JUSTIFIED and no COLUMN clause; it is legal at 85, where the
      *> same program is the 85 test of that rule. Its control
      *> suite02-justified-without-column-control is the program with a
      *> COLUMN clause in the entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW3JUS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "TW3JUS.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-C PIC X(5) VALUE "ABC".
       REPORT SECTION.
       RD  R1.
       01  DET TYPE DETAIL LINE PLUS 1.
<<         05  G2 PIC X(5) SOURCE WS-C JUSTIFIED RIGHT.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "MAIN".
           STOP RUN.
