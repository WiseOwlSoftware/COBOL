      *>--- conformance-case
      *> id: value-two-levels-below-a-redefines-clause-85-at-2002
      *> rules: [2002-SR-13.16.42.2-10, 2014-SR-13.18.44.2-9,
      *>    SR-13.18.44.3-9]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "both clauses are in the text"}
      *> control: value-clauses-that-comply-85-at-2002
      *> source-format: fixed
      *>---
      *> §1985:VI.5.15.6 GR2: "The VALUE clause must not be stated in a
      *> data description entry that contains a REDEFINES clause, or in
      *> an entry that is subordinate to an entry containing a REDEFINES
      *> clause." B2 is two levels below B, which has the REDEFINES
      *> clause; the group B1 between them has none.
      *> Fails if the compiler looks at the group directly above only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1006VT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9(2) VALUE 99.
       01  C1 PIC 9 VALUE 5.
           88  C5 VALUE 5.
       01  N PIC 9 VALUE IS 5.
       01  A PIC X(4).
       01  B REDEFINES A.
           05  B1.
<<             10  B2 PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "WXYZ" TO A.
           IF C5 DISPLAY "C5".
           IF W = 99 AND N = 5 DISPLAY "W N".
           DISPLAY B2.
           STOP RUN.
