      *>--- conformance-case
      *> id: r85-relative-file-in-two-entries
      *> rules: [1985-SR-VIII.2.3.3-2]
      *> flag: {kind: syntax, at: [85], conflict: "two file control
      *>    entries have the file-name F1"}
      *> control: r85-relative-file-in-two-entries-control
      *> source-format: fixed
      *>---
      *> §1985:VIII.2.3.3 SR2: "Each file-name in the Data Division
      *> must be specified only once in the FILE-CONTROL paragraph."
      *> The relative file F1 is the subject of two file control
      *> entries.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85B1F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
<<         SELECT F1 ASSIGN TO "R85B1F1.DAT"
               ORGANIZATION IS RELATIVE.
<<         SELECT F1 ASSIGN TO "R85B1F2.DAT"
               ORGANIZATION IS RELATIVE.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC.
           05  F1-K PIC X(2).
           05  F1-V PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
