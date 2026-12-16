      *>--- conformance-case
      *> id: suite02-data-records-flagged
      *> rules: [1985-FMT-VII.3.5.2]
      *> flag: {kind: syntax, at: [2002]}
      *> control: suite02-data-records-control
      *> constructs: [data-records-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:VII.3.5.1 p1: "The DATA RECORDS clause serves only as
      *> documentation for the names of data records within their
      *> associated file. The DATA RECORDS clause is an obsolete
      *> element in Standard COBOL because"
      *> §2002:F.1 item 1: "classified as obsolete in the previous
      *> COBOL standard, have been removed from this International
      *> Standard"
      *> The line whose sequence number area reads << writes the DATA
      *> RECORDS clause, the one violation at 2002; it is legal at 85,
      *> where the same program is the 85 test of that rule. Its
      *> control suite02-data-records-control is the program without
      *> the clause, a file description entry that names the file
      *> alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW2DRC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO SEQFILE.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE
<<         DATA RECORD IS SEQ-REC.
       01  SEQ-REC PIC X(8).
       PROCEDURE DIVISION.
       P0.
           DISPLAY "MAIN".
           STOP RUN.
