      *>--- conformance-case
      *> id: r85-perform-range-over-two-declarative-sections
      *> rules: [1985-SR-VI.6.21.3-11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.6.21.3 SR11: "Where procedure-name-1 and
      *> procedure-name-2 are both specified and either is the name of
      *> a procedure in the declaratives portion of the Procedure
      *> Division, both must be procedure-names in the same declarative
      *> section."
      *> D1P and D2P are in two declarative sections.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C47.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "own85c47.dat".
           SELECT F2 ASSIGN TO "own85d47.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(10).
       FD  F2.
       01  R2 PIC X(10).
       WORKING-STORAGE SECTION.
       01  N PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       D1P.
           ADD 1 TO N.
       D2 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F2.
       D2P.
           ADD 10 TO N.
       END DECLARATIVES.
       MS SECTION.
       M.
           PERFORM D1P THRU D2P.
           STOP RUN.
       MP.
           ADD 100 TO N.
