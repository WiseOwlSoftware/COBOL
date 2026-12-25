      *>--- conformance-case
      *> id: r85-go-to-another-declarative-section-control
      *> rules: [1985-GR-VII.4.6.4-3, 1985-GR-VIII.4.8.4-3,
      *>    1985-GR-IX.4.8.4-3, 1985-GR-XIII.4.8.4-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-go-to-another-declarative-section: the same
      *> program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7H17C.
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
           PERFORM D1-P.
       END DECLARATIVES.
       MAIN-S SECTION.
       M1.
           PERFORM D2-P.
           DISPLAY "RETURNED".
           STOP RUN.
