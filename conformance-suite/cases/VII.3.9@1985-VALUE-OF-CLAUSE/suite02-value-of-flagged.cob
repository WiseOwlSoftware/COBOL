      *>--- conformance-case
      *> id: suite02-value-of-flagged
      *> rules: [1985-FMT-VII.3.9.2]
      *> flag: {kind: syntax, at: [2002]}
      *> control: suite02-value-of-control
      *> constructs: [value-of-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:VII.3.9.1 p1: "The VALUE OF clause particularizes the
      *> description of an item in the label records associated with a
      *> file. The VALUE OF clause is an obsolete element in Standard
      *> COBOL because"
      *> §2002:F.1 item 1: "classified as obsolete in the previous
      *> COBOL standard, have been removed from this International
      *> Standard"
      *> The line whose sequence number area reads << writes the VALUE
      *> OF clause, the one violation at 2002; it is legal at 85, where
      *> the same program is the 85 test of that rule. Its control
      *> suite02-value-of-control is the program without the clause, a
      *> file description entry that names the file alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW2VOF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO SEQFILE.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE
<<         VALUE OF FILE-ID IS "SEQFILE".
       01  SEQ-REC PIC X(8).
       PROCEDURE DIVISION.
       P0.
           DISPLAY "MAIN".
           STOP RUN.
