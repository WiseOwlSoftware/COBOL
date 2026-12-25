      *>--- conformance-case
      *> id: r85-sort-file-without-description
      *> rules: [1985-SR-XI.2.3.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-sort-file-without-description-control
      *> source-format: fixed
      *>---
      *> §1985:XI.2.3.3 SR1: "Each sort or merge file specified in the
      *> SELECT clause must have a sort-merge file description entry in
      *> the Data Division of the same program." SR2 has a file control
      *> entry and no description entry in the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85YCF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRT ASSIGN TO "R85YCF1.TMP".
<<         SELECT SR2 ASSIGN TO "R85YCF2.TMP".
       DATA DIVISION.
       FILE SECTION.
       SD  SRT.
       01  SRT-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
