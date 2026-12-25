      *>--- conformance-case
      *> id: r85-perform-range-out-of-declaratives
      *> rules: [1985-SR-VI.6.21.3-11]
      *> flag: {kind: syntax, at: [85]}
      *> control: perform-range-across-declarative-sections-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.21.3 SR11: "Where procedure-name-1 and
      *> procedure-name-2 are both specified and either is the name of a
      *> procedure in the declaratives portion of the Procedure
      *> Division, both must be procedure-names in the same declarative
      *> section."
      *> D1P is in the declaratives and M1 is not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFDECLO.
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
<<         PERFORM D1P THRU M1.
           STOP RUN.
