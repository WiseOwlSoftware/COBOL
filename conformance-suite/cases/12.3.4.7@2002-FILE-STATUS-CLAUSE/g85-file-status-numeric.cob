      *>--- conformance-case
      *> id: g85-file-status-numeric
      *> rules: [2002-SR-12.3.4.7.2-2, 1985-SR-VII.2.5.3-2]
      *> flag: {kind: syntax, at: [85, 2002]}
      *> control: g85-file-status-numeric-control
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.7.2 SR2 - "Data-name-1 shall be a two-character
      *> data item of the category alphanumeric": FS-BAD has two
      *> characters and is numeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FSTATBB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "FSTATBB.DAT"
<<             FILE STATUS IS FS-BAD.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1.
           05 R1-A PIC X(2).
           05 FILLER PIC X(2).
       WORKING-STORAGE SECTION.
       01  FS-GOOD PIC XX.
       01  FS-BAD PIC 99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1.
           CLOSE F1.
           DISPLAY "DONE".
           STOP RUN.
