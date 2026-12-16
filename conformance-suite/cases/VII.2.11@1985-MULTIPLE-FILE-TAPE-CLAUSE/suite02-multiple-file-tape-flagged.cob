      *>--- conformance-case
      *> id: suite02-multiple-file-tape-flagged
      *> rules: [1985-FMT-VII.2.11.2]
      *> flag: {kind: syntax, at: [2002]}
      *> control: suite02-multiple-file-tape-control
      *> constructs: [multiple-file-tape-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:VII.2.11.1 p1: "The MULTIPLE FILE TAPE clause specifies
      *> the location of files on a multiple file reel. The MULTIPLE
      *> FILE TAPE clause is an obsolete element in Standard COBOL
      *> because it is"
      *> §2002:F.1 item 1: "classified as obsolete in the previous
      *> COBOL standard, have been removed from this International
      *> Standard"
      *> The line whose sequence number area reads << writes the
      *> MULTIPLE FILE TAPE clause, the one violation at 2002; it is
      *> legal at 85, where the same program is the 85 test of that
      *> rule. Its control suite02-multiple-file-tape-control is the
      *> program with a SAME AREA clause in the I-O-CONTROL paragraph
      *> where the MULTIPLE FILE clause stood.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW2MFT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO FILE1.
           SELECT F2 ASSIGN TO FILE2.
       I-O-CONTROL.
<<         MULTIPLE FILE TAPE CONTAINS F1 POSITION 1 F2 POSITION 2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(8).
       FD  F2.
       01  R2 PIC X(8).
       PROCEDURE DIVISION.
       P0.
           DISPLAY "MAIN".
           STOP RUN.
