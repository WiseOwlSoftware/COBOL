      *>--- conformance-case
      *> id: type-external-clause-for-the-parameter-only
      *> rules: [GR-8.5.3.1-p6]
      *> flag: {kind: syntax, at: {from: 2023}, why: "Both type
      *>    declarations and the CALL are in the source text"}
      *> control: type_external_clause_in_both_declarations
      *> source-format: fixed
      *>---
      *> §2023:8.5.3.1: two type declarations are equivalent when "both
      *> have the same presence or absence of the EXTERNAL clause and
      *> the STRONG phrase".
      *> The argument and the formal parameter are data-pointers, each
      *> restricted to the T of its own program: "If either is a
      *> restricted pointer, both shall be restricted and of the same
      *> type" (§2023:14.8.2.3.2). The two T differ in this alone: that
      *> of the called program, to which the formal parameter is
      *> restricted, has the EXTERNAL clause
      *> (type-external-clause-differs has the reverse).
      *> The parameter is a pointer, because a record of a type with
      *> the EXTERNAL clause is itself external (13.18.22.4 GR3), and
      *> SR1 has no external record in the linkage section.
      *> Fails if the marked CALL is accepted: a compiler that looks at
      *> the EXTERNAL clause of the argument's type alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ETEXP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF STRONG.
           05  A PIC X(3).
       01  T-PTR TYPEDEF USAGE POINTER TO T.
       01  PT TYPE T-PTR.
       PROCEDURE DIVISION.
       MAIN-P.
           SET PT TO NULL
<<         CALL "ETEXPS" AS NESTED USING PT
           DISPLAY "BACK"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ETEXPS.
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
       END PROGRAM ETEXPS.
       END PROGRAM ETEXP.
