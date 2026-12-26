      *>--- conformance-case
      *> id: g2-search-identifier-1-subscripted
      *> rules: [2002-SR-14.8.34.2-1, 2014-SR-14.9.34.2-1]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: g2-search-nested-unsubscripted
      *> source-format: fixed
      *>---
      *> §2002:14.8.34.2 SR1 (§2014:14.9.34.2 SR1): "Identifier-1
      *> shall not be subscripted or reference modified and its data
      *> description entry shall contain an OCCURS clause including an
      *> INDEXED phrase." E is a table in each ROW, and the marked
      *> statement subscripts it for the enclosing table. No subscript
      *> is allowed at these editions, also not this one, which the
      *> text of 2023 allows. Fails if only a subscript for the table
      *> searched is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SRN01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T VALUE "ABCDEF".
          05 ROW OCCURS 2 INDEXED BY OX.
             10 E PIC X OCCURS 3 INDEXED BY IX.
       01 N1 PIC 9.
       01 N2 PIC 9.
       01  N1-E PIC X.
       01  N2-E PIC X.
       PROCEDURE DIVISION.
       MAIN.
           SET OX TO 2.
           SET IX TO 1.
<<         SEARCH E(OX)
               AT END DISPLAY "NOT-FOUND E"
               WHEN E(OX, IX) = "E"
                   SET N1 TO OX
                   SET N2 TO IX
                   MOVE N1 TO N1-E
                   MOVE N2 TO N2-E
                   DISPLAY "FOUND OX=" N1-E " IX=" N2-E
           END-SEARCH.
           SET IX TO 1.
           SEARCH E
               AT END
                   SET N1 TO OX
                   MOVE N1 TO N1-E
                   DISPLAY "AT END B OX=" N1-E
               WHEN E(OX, IX) = "B"
                   SET N2 TO IX
                   MOVE N2 TO N2-E
                   DISPLAY "FOUND B IX=" N2-E
           END-SEARCH.
           STOP RUN.
