      *>--- conformance-case
      *> id: perform-range-across-declarative-sections-control
      *> rules: [2002-SR-14.8.27.2-9, 2014-SR-14.9.27.2-9,
      *>    SR-14.9.28.3-11, 1985-SR-VI.6.21.3-11]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> perform-range-across-declarative-sections:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFDECL-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pfdecl1.dat".
           SELECT F2 ASSIGN TO "pfdecl2.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X.
       FD  F2.
       01  R2 PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       D1P.
           DISPLAY "D1".
       D2 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F2.
       D2P.
           DISPLAY "D2".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           PERFORM D1P.
           STOP RUN.
