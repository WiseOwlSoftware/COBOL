      *>--- conformance-case
      *> id: pb7726-file-status-variable-length
      *> rules: [SR-12.4.5.8.3-3, 2014-SR-12.4.4.7.2-3]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: pb7726-file-status-variable-length-control
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> The FILE STATUS item is not a variable-length group
      *> (§2014:12.4.4.7.2 SR3, §2023:12.4.5.8.3 SR3). (kb/Work PB7726)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7726CE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb7726ce.dat"
<<             FILE STATUS IS G.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC X DYNAMIC LENGTH LIMIT 2.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
