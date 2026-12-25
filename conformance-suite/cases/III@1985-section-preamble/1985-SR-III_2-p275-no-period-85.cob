      *>--- conformance-case
      *> id: 1985-SR-III_2-p275-no-period-85
      *> rules: [1985-SR-III.2-p275]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-III_2-p275-no-period-85-control
      *> source-format: fixed
      *>---
      *> §1985:III.2 p275: a section header is "A combination of words
      *> followed by a separator period that indicates the beginning of
      *> a section in the Environment, Data, and Procedure Division."
      *> No period follows the marked header; the USE statement of the
      *> declarative section comes next.
      *> A compiler that ends the header at the word SECTION fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SECNOP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "secper85.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-R PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
<<     D1 SECTION USE AFTER ERROR PROCEDURE ON F.
       D1-P.
           DISPLAY "D1".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           DISPLAY "M".
           STOP RUN.
