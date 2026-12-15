      *>--- conformance-case
      *> id: suite02-open-reversed-control
      *> rules: [FMT-14.9.27.2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of suite02-open-reversed-flagged: the program with
      *> the same OPEN statement without the REVERSED phrase. It
      *> displays MAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW2REC.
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
           OPEN INPUT SEQ-FILE.
           CLOSE SEQ-FILE.
