      *>--- conformance-case
      *> id: synchronized_items_in_a_table
      *> rules: [2014-GR-8.5.1.5.4-1]
      *> accept: [2014]
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> §2014:8.5.1.5.4: "Synchronization is accomplished in two
      *> ways: 1) By use of the SYNCHRONIZED clause." The clause is
      *> written in each of its forms, in items between one-character
      *> items of a table element, so that where the implementation
      *> synchronizes them it must put filler between the items of an
      *> element and after it. Where the items go is the
      *> implementor's; that every item of every occurrence keeps its
      *> own value is not. All are stored, then all are read, and a
      *> copy of the table by a group MOVE is read too.
      *> Fails if a synchronized item overlaps a neighbour, or if the
      *> distance between two occurrences leaves the filler out: a
      *> store then changes another item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYNCTAB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  T OCCURS 3 TIMES.
               10  C1 PIC X.
               10  N1 PIC 9(9) USAGE BINARY SYNCHRONIZED.
               10  C2 PIC X.
               10  N2 PIC 9(4) USAGE BINARY SYNC RIGHT.
               10  C3 PIC X.
               10  N3 PIC 9(4) USAGE BINARY SYNCHRONIZED LEFT.
               10  C4 PIC X.
       01  R-2.
           05  T-2 OCCURS 3 TIMES.
               10  D1 PIC X.
               10  M1 PIC 9(9) USAGE BINARY SYNCHRONIZED.
               10  D2 PIC X.
               10  M2 PIC 9(4) USAGE BINARY SYNC RIGHT.
               10  D3 PIC X.
               10  M3 PIC 9(4) USAGE BINARY SYNCHRONIZED LEFT.
               10  D4 PIC X.
       01  I  PIC 9.
       01  E1 PIC Z(8)9.
       01  E2 PIC Z(3)9.
       01  E3 PIC Z(3)9.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
               MOVE "A" TO C1 (I)
               COMPUTE N1 (I) = 999999990 + I
               MOVE "B" TO C2 (I)
               COMPUTE N2 (I) = 9990 + I
               MOVE "C" TO C3 (I)
               COMPUTE N3 (I) = 100 * I
               MOVE "D" TO C4 (I)
           END-PERFORM
           MOVE R TO R-2
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
               MOVE N1 (I) TO E1
               MOVE N2 (I) TO E2
               MOVE N3 (I) TO E3
               DISPLAY C1 (I) E1 C2 (I) E2 C3 (I) E3 C4 (I)
           END-PERFORM
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
               MOVE M1 (I) TO E1
               MOVE M2 (I) TO E2
               MOVE M3 (I) TO E3
               DISPLAY D1 (I) E1 D2 (I) E2 D3 (I) E3 D4 (I)
           END-PERFORM
           STOP RUN.
