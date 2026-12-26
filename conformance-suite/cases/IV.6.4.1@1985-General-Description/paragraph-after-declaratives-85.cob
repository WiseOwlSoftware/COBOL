      *>--- conformance-case
      *> id: paragraph-after-declaratives-85
      *> rules: [1985-SR-IV.6.4.1.2-p1]
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5924-declaratives-first-85
      *> source-format: fixed
      *>---
      *> §1985:IV.6.4.1.2: "If one paragraph is in a section, all
      *> paragraphs must be in sections." D1-P is in a section of the
      *> declaratives, and P1 is in none. Fails if the check looks at the
      *> nondeclarative portion alone, where no section stands.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85PDC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB5924DCL.DAT"
           ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC  PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       D1-P.
           DISPLAY "ERR".
       END DECLARATIVES.
<<     P1.
           DISPLAY "MAIN".
           STOP RUN.
