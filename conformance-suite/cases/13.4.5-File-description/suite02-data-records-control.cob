      *>--- conformance-case
      *> id: suite02-data-records-control
      *> rules: [FMT-13.4.5.2, 2014-FMT-13.2.1, 2014-FMT-13.4.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of suite02-data-records-flagged: the program
      *> without the clause, a file description entry that names the
      *> file alone. It displays MAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW2DRK.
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
