      *>--- conformance-case
      *> id: 1985-SR-III_2-p275-no-period-85-control
      *> rules: [1985-SR-III.2-p275]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-III_2-p275-no-period-85: the header of D1
      *> has its period.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SECPER.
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
<<     D1 SECTION. USE AFTER ERROR PROCEDURE ON F.
       D1-P.
           DISPLAY "D1".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           DISPLAY "M".
           STOP RUN.
