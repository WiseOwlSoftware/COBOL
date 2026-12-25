      *>--- conformance-case
      *> id: pb1080-file-status-dynamic-length
      *> rules: [SR-12.4.5.8.3-3, 2014-SR-12.4.4.7.2-3]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: pb1080-file-status-dynamic-length-control
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> kb/Work PB1080. §2023:12.4.5.8.3 SR3 (§2014:12.4.4.7.2 SR3) -
      *> "Data-name-1 shall not reference a dynamic-length elementary
      *> item or a variable-length group." The DYNAMIC LENGTH clause
      *> begins in COBOL-2014, so the program is refused at 2014 and
      *> 2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1080DL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
<<         SELECT F1 ASSIGN TO "pb1080dl.dat" FILE STATUS IS FS-1.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(10).
       WORKING-STORAGE SECTION.
       01 FS-1 PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
