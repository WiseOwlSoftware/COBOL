      *>--- conformance-case
      *> id: suite02-control-index-data-item-flagged
      *> rules: [2002-SR-13.16.58.2-9]
      *> flag: {kind: syntax, at: [2002]}
      *> control: suite02-control-index-data-item-control
      *> source-format: fixed
      *>---
      *> §2002:13.16.58.2 SR9: "An index data item may be referenced
      *> explicitly only in a SEARCH or SET statement, a relation
      *> condition, an intrinsic function argument, an inline method
      *> invocation argument, the USING phrase of a procedure division
      *> header, or the USING phrase of a CALL or INVOKE statement."
      *> The line whose sequence number area reads << is the one
      *> violation at 2002, the CONTROL clause that names the index
      *> data item WS-IX; it is legal at 85, where the same program is
      *> the 85 test of that rule. Its control suite02-control-index-
      *> data-item-control is the program with the CONTROL clause
      *> naming the numeric item WS-CTL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW3CIX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "TW3CIX.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-IX USAGE INDEX.
       01  WS-CTL PIC 9 VALUE 1.
       REPORT SECTION.
<<     RD  R1 CONTROL IS WS-IX.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X VALUE "A".
           05  COLUMN 3 PIC 9 SOURCE WS-CTL.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "MAIN".
           STOP RUN.
