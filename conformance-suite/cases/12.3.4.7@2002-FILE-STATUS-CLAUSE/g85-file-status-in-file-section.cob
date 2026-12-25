      *>--- conformance-case
      *> id: g85-file-status-in-file-section
      *> rules: [2002-SR-12.3.4.7.2-2, 1985-SR-VII.2.5.3-2]
      *> flag: {kind: syntax, at: [85, 2002]}
      *> control: g85-file-status-in-file-section-control
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.7.2 SR2 - "defined in the working-storage,
      *> local-storage, or linkage section": FS-BAD is a two-character
      *> alphanumeric item of the file section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FSTATCB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "FSTATCB.DAT"
<<             FILE STATUS IS FS-BAD.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1.
           05 FS-BAD PIC X(2).
           05 FILLER PIC X(2).
       WORKING-STORAGE SECTION.
       01  FS-GOOD PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1.
           CLOSE F1.
           DISPLAY "DONE".
           STOP RUN.
