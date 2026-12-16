      *>--- conformance-case
      *> id: suite02-label-records-control
      *> rules: [FMT-13.4.5.2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of suite02-label-records-flagged: the program
      *> without the clause, a file description entry that names the
      *> file alone. It displays MAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW2LBC.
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
