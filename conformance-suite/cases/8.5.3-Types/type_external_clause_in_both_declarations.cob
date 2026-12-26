      *>--- conformance-case
      *> id: type_external_clause_in_both_declarations
      *> rules: [GR-8.5.3.1-p6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.5.3.1: two type declarations are equivalent when "both
      *> have the same presence or absence of the EXTERNAL clause and
      *> the STRONG phrase".
      *> The argument and the formal parameter are data-pointers, each
      *> restricted to the T of its own program: "If either is a
      *> restricted pointer, both shall be restricted and of the same
      *> type" (§2023:14.8.2.3.2). Both T have the EXTERNAL clause, so
      *> the CALL is legal. The control of
      *> type-external-clause-for-the-parameter-only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ETEXB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF STRONG EXTERNAL.
           05  A PIC X(3).
       01  T-PTR TYPEDEF USAGE POINTER TO T.
       01  PT TYPE T-PTR.
       PROCEDURE DIVISION.
       MAIN-P.
           SET PT TO NULL
           CALL "ETEXBS" AS NESTED USING PT
           DISPLAY "BACK"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ETEXBS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF STRONG EXTERNAL.
           05  A PIC X(3).
       01  T-PTR TYPEDEF USAGE POINTER TO T.
       LINKAGE SECTION.
       01  P TYPE T-PTR.
       PROCEDURE DIVISION USING P.
       MAIN-P.
           IF P = NULL
               DISPLAY "NULL"
           END-IF
           GOBACK.
       END PROGRAM ETEXBS.
       END PROGRAM ETEXB.
