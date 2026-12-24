      *>--- conformance-case
      *> id: suite14_same_as_unsubscripted
      *> rules: [SR-13.18.49.3-1, 2014-SR-13.18.49.2-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:13.18.49.2 SR1: "Data-name-1 shall not be subscripted."
      *> The legal side: TB, a level 1 group that holds a table, and
      *> CD-X, an elementary item, are named without a subscript. TB
      *> may hold one: "items subordinate to data-name-1 may contain
      *> OCCURS clauses" (SR5). A member of the table itself could not
      *> be named, since "each table element reference shall be
      *> subscripted" (§2014:8.4.1.2.2 SR5).
      *> "The effect of the SAME AS clause is as though the data
      *> description identified by data-name-1 had been coded in place
      *> of the SAME AS clause" (§2014:13.18.49.3 GR1): W1 is PIC X(3),
      *> so a fourth character is lost, and W2 is a group with a table
      *> of two rows, whose AMT items are edited.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14SAUNS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TB.
           05  ROW OCCURS 2 TIMES.
               10  LET PIC X.
               10  AMT PIC Z9.
       01  H.
           05  CD-X PIC X(3).
       01  W.
           05  W1 SAME AS CD-X.
           05  W2 SAME AS TB.
       01  X3 PIC X(3).
       01  X1 PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCD" TO W1
           MOVE "P" TO LET OF W2 (1)
           MOVE 7 TO AMT OF W2 (1)
           MOVE "Q" TO LET OF W2 (2)
           MOVE 42 TO AMT OF W2 (2)
           MOVE W1 TO X3
           DISPLAY "[" X3 "]"
           MOVE LET OF W2 (1) TO X1
           IF AMT OF W2 (1) = " 7"
               DISPLAY X1 " 7"
           ELSE
               DISPLAY X1 " ?"
           END-IF
           MOVE LET OF W2 (2) TO X1
           IF AMT OF W2 (2) = "42"
               DISPLAY X1 " 42"
           ELSE
               DISPLAY X1 " ?"
           END-IF
           STOP RUN.
