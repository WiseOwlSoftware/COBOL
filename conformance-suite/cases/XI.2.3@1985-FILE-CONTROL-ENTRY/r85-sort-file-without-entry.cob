      *>--- conformance-case
      *> id: r85-sort-file-without-entry
      *> rules: [1985-SR-XI.2.3.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-sort-file-without-entry-control
      *> source-format: fixed
      *>---
      *> §1985:XI.2.3.3 SR1: "Each sort or merge file described in the
      *> Data Division must be specified only once in the FILE-CONTROL
      *> paragraph." The sort file SR2 has no file control entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85YBF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRT ASSIGN TO "R85YBF1.TMP".
       DATA DIVISION.
       FILE SECTION.
       SD  SRT.
       01  SRT-REC PIC X(4).
<<     SD  SR2.
       01  SR2-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
