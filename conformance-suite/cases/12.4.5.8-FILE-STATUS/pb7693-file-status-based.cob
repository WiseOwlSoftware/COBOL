      *>--- conformance-case
      *> id: pb7693-file-status-based
      *> rules: [SR-12.4.5.8.3-4]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: pb7693-file-status-based-control
      *> source-format: fixed
      *>---
      *> kb/Work PB7693. §2023:12.4.5.8.3 SR4 - "Data-name-1 shall not
      *> be subject to a BASED clause in its data description." Here
      *> the BASED clause is of the group the item belongs to. The rule
      *> begins in COBOL-2023; COBOL-2002 and COBOL-2014 accept the
      *> program (pb7693_file_status_based_item).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7693RF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
<<         SELECT F1 ASSIGN TO "pb7693rf.dat" FILE STATUS IS FS-1.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(10).
       WORKING-STORAGE SECTION.
       01 FS-G BASED.
          05 FILLER PIC X.
          05 FS-1 PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
