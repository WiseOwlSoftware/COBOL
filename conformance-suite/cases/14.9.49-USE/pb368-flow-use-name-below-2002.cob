      *>--- conformance-case
      *> id: pb368-flow-use-name-below-2002
      *> rules: [GR-14.9.49.4-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The REJECT half of conformance:cases/14.9.49-USE/pb368_flow_use_reentrancy.
      *> EC-FLOW-USE is the exception-name ISO §2023:14.9.49.4 GR2 sets to
      *> exist, and §2023:14.6.13.1.6 Table 13 carries it as Fatal; both
      *> belong to the exception-condition facility ISO/IEC 1989:2002
      *> introduced, so a declarative naming it below COBOL-2002 is
      *> refused. COBOL-85 has no exception-condition model at all: the
      *> USE format-3 header is refused by its own gate (COBOL0877), and
      *> the name inside it is not judged against an edition window as
      *> well (kb/Work PB7363: one mistake, one diagnostic).
      *> This fixture carries NO >>TURN directive on purpose: that would
      *> be refused first (COBOL0900 — the §2023:7.3 directive facility is
      *> itself 2002+) and the case would pin the directive's gate.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB368N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb368n1-absent.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS1.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC   PIC X(10).
       WORKING-STORAGE SECTION.
       01  FS1      PIC XX VALUE "00".
       PROCEDURE DIVISION.
       DECLARATIVES.
       DFU SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-USE.
       DFU-P.
           DISPLAY "FLOW-USE-HANDLER".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN INPUT F1.
           DISPLAY "AFTER".
           STOP RUN.
