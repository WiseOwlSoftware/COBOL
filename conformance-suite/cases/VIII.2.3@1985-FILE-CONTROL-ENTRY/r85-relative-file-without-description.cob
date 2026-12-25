      *>--- conformance-case
      *> id: r85-relative-file-without-description
      *> rules: [1985-SR-VIII.2.3.3-2,
      *>    2014-SR-12.4.4.2-3, 2002-SR-12.3.4.2-3, SR-12.4.5.2-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: r85-relative-file-without-description-control
      *> source-format: fixed
      *>---
      *> §1985:VIII.2.3.3 SR2: "Each file-name specified in the SELECT
      *> clause must have a file description entry in the Data Division
      *> of the same program." The relative file F2 has a file control
      *> entry and no file description entry.
      *> From 2002 the rule stands under ALL FORMATS: "For each
      *> file-name specified in a SELECT clause, there shall be a file
      *> description entry or a sort-merge file description entry"
      *> (§2023:12.4.5.2 SR3, §2014:12.4.4.2 SR3 and §2002:12.3.4.2 SR3
      *> the same).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85B2F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85B2F1.DAT"
               ORGANIZATION IS RELATIVE.
<<         SELECT F2 ASSIGN TO "R85B2F2.DAT"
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
