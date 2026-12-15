      *>--- conformance-case
      *> id: suite02-open-reversed-flagged
      *> rules: [1985-FMT-VII.4.3.2]
      *> flag: {kind: syntax, at: [2002]}
      *> control: suite02-open-reversed-control
      *> constructs: [open-reversed-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:VII.4.3.1 p1: "The OPEN statement initiates the
      *> processing of files. The REVERSED phrase is an obsolete
      *> element in Standard COBOL because it is to be deleted from the
      *> next revision of Standard"
      *> §2002:F.1 item 1: "classified as obsolete in the previous
      *> COBOL standard, have been removed from this International
      *> Standard"
      *> The line whose sequence number area reads << writes the OPEN
      *> statement with the REVERSED phrase, the one violation at 2002;
      *> it is legal at 85, where the same program is the 85 test of
      *> that rule. Its control suite02-open-reversed-control is the
      *> program with the same OPEN statement without the REVERSED
      *> phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW2REV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO SEQFILE.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE.
       01  SEQ-REC PIC X(8).
       PROCEDURE DIVISION.
       P0.
           DISPLAY "MAIN".
           STOP RUN.
       P1.
<<         OPEN INPUT SEQ-FILE REVERSED.
           CLOSE SEQ-FILE.
