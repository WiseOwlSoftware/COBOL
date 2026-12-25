      *>--- conformance-case
      *> id: perform-range-from-the-main-part-to-a-declarative
      *> rules: [2002-SR-14.8.27.2-9, 2014-SR-14.9.27.2-9,
      *>    SR-14.9.28.3-11]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: perform-range-across-declarative-sections-control
      *>---
      *> §2023:14.9.28.3 SR11 (§2014:14.9.27.2 SR9, §2002:14.8.27.2 SR9):
      *> "When procedure-name-1 and procedure-name-2 are both specified
      *> and either is the name of a procedure in the declaratives
      *> portion of the procedure division, both shall be procedure-names
      *> in the same declarative section."
      *> D1P is in the declaratives and M1 is not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFDECL2.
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
<<         PERFORM M1 THRU D1P.
           STOP RUN.
