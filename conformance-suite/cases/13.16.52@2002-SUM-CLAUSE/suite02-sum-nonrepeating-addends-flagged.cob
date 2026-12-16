      *>--- conformance-case
      *> id: suite02-sum-nonrepeating-addends-flagged
      *> rules: [2002-SR-13.16.52.2-3]
      *> flag: {kind: syntax, at: [2002]}
      *> control: suite02-sum-nonrepeating-addends-control
      *> source-format: fixed
      *>---
      *> §2002:13.16.52.2 SR3b: "If data-name-1 is specified in the
      *> same report group description as the subject of the entry,
      *> data-name-1 shall be a repeating item, as defined in 13.13,
      *> Report group description entry, general rule 3, and subject to
      *> at least one more level of repetition than the subject of the
      *> entry."
      *> The line whose sequence number area reads << is the one
      *> violation at 2002, the SUM clause of TOT, whose addends SA and
      *> SB are non-repeating entries of its own report group; it is
      *> legal at 85, where the same program is the 85 test of that
      *> rule. Its control suite02-sum-nonrepeating-addends-control is
      *> the program with SA and SB moved to the control footing of the
      *> lower level of control WS-K, a different report group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW3SUA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "TW3SUA.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-A PIC 9 VALUE 2.
       01  WS-K PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 CONTROLS ARE FINAL WS-K PAGE LIMIT IS 10 LINES.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9 SOURCE WS-A.
       01  CFG TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05  SA COLUMN 1 PIC 99 SUM WS-A.
           05  SB COLUMN 5 PIC 99 SUM WS-A.
<<         05  TOT COLUMN 9 PIC 999 SUM SA SB.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "MAIN".
           STOP RUN.
