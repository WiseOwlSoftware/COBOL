      *>--- conformance-case
      *> id: r85-sort-file-in-two-entries
      *> rules: [1985-SR-XI.2.3.3-1]
      *> flag: {kind: syntax, at: [85], conflict: "two file control
      *>    entries have the file-name SRT"}
      *> control: r85-sort-file-in-two-entries-control
      *> source-format: fixed
      *>---
      *> §1985:XI.2.3.3 SR1: "Each sort or merge file described in the
      *> Data Division must be specified only once in the FILE-CONTROL
      *> paragraph." The sort file SRT is the subject of two file
      *> control entries.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85YAF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
<<         SELECT SRT ASSIGN TO "R85YAF1.TMP".
<<         SELECT SRT ASSIGN TO "R85YAF2.TMP".
       DATA DIVISION.
       FILE SECTION.
       SD  SRT.
       01  SRT-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
