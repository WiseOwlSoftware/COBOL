      *>--- conformance-case
      *> id: r85-relative-file-without-description-control
      *> rules: [1985-SR-VIII.2.3.3-2,
      *>    2014-SR-12.4.4.2-3, 2002-SR-12.3.4.2-3, SR-12.4.5.2-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §1985:VIII.2.3.3 SR2: "Each file-name specified in the SELECT
      *> clause must have a file description entry in the Data Division
      *> of the same program." The program without the violation; the
      *> control of r85-relative-file-without-description.
      *> From 2002 the rule stands under ALL FORMATS: "For each
      *> file-name specified in a SELECT clause, there shall be a file
      *> description entry or a sort-merge file description entry"
      *> (§2023:12.4.5.2 SR3, §2014:12.4.4.2 SR3 and §2002:12.3.4.2 SR3
      *> the same).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85B2C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85B2C1.DAT"
               ORGANIZATION IS RELATIVE.
           SELECT F2 ASSIGN TO "R85B2C2.DAT"
               ORGANIZATION IS RELATIVE.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC.
           05  F1-K PIC X(2).
           05  F1-V PIC X(3).
       FD  F2.
       01  F2-REC.
           05  F2-K PIC X(2).
           05  F2-V PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
