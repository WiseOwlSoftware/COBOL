      *>--- conformance-case
      *> id: file-status-one-character
      *> rules: [SR-12.4.5.8.3-2, 2014-SR-12.4.4.7.2-2,
      *>    2002-SR-12.3.4.7.2-2, 1985-SR-VII.2.5.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: g85-file-status-three-characters-control
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.8.3 SR2 - "Data-name-1 shall reference a
      *> two-character data item of the category alphanumeric": FS-BAD
      *> has one character. g85-file-status-three-characters and
      *> pb1080-file-status-three-characters have one too many. Fails
      *> if only a longer item is flagged.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FSTATAC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "FSTATAC.DAT"
<<             FILE STATUS IS FS-BAD.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1.
           05 R1-A PIC X(2).
           05 FILLER PIC X(2).
       WORKING-STORAGE SECTION.
       01  FS-GOOD PIC XX.
       01  FS-BAD PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1.
           CLOSE F1.
           DISPLAY "DONE".
           STOP RUN.
