      *>--- conformance-case
      *> id: search-of-an-item-without-occurs-85
      *> rules: [1985-SR-VI.6.22.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: search-of-an-item-without-occurs-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.22.3 SR1: identifier-1 "must not be subscripted or
      *> reference modified, but its description must contain an OCCURS
      *> clause including an INDEXED BY phrase". PLAIN, the identifier-1
      *> of the marked statement, is no table: its description has no
      *> OCCURS clause. Fails if the statement is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCHPL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T VALUE "ABC".
           05  E PIC X OCCURS 3 TIMES INDEXED BY IX.
       01  PLAIN PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 1.
<<         SEARCH PLAIN
               AT END DISPLAY "NOT FOUND"
               WHEN E (IX) = "C" DISPLAY "FOUND " E (IX).
           STOP RUN.
