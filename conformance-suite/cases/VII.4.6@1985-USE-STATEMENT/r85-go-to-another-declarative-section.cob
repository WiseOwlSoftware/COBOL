      *>--- conformance-case
      *> id: r85-go-to-another-declarative-section
      *> rules: [1985-GR-VII.4.6.4-3, 1985-GR-VIII.4.8.4-3,
      *>    1985-GR-IX.4.8.4-3, 1985-GR-XIII.4.8.4-3]
      *> flag: {kind: syntax, at: [85], why: "the clause and what it
      *>    conflicts with are written in the program"}
      *> control: r85-go-to-another-declarative-section-control
      *> source-format: fixed
      *>---
      *> §1985:VII.4.6.4 GR3 (and §1985:VIII.4.8.4 GR3, §1985:IX.4.8.4
      *> GR3, §1985:XIII.4.8.4 GR3): "Procedure-names associated with a
      *> USE statement may be referenced in a different declarative
      *> section or in a nondeclarative procedure only with a PERFORM
      *> statement." The procedure of D2 refers to a paragraph of D1,
      *> another declarative section, with GO TO; the control does it
      *> with PERFORM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7H17.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "R7EGDS1".
           SELECT G ASSIGN TO "R7EGDS2".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-R PIC X(2).
       FD  G.
       01  G-R PIC X(2).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       D1-P.
           DISPLAY "PROCEDURE OF F".
       D2 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON G.
       D2-P.
           DISPLAY "PROCEDURE OF G".
<<         GO TO D1-P.
       END DECLARATIVES.
       MAIN-S SECTION.
       M1.
           PERFORM D2-P.
           DISPLAY "RETURNED".
           STOP RUN.
