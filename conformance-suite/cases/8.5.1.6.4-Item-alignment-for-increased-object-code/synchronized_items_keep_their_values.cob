      *>--- conformance-case
      *> id: synchronized_items_keep_their_values
      *> rules: [GR-8.5.1.6.4-1]
      *> accept: {from: 2023}
      *> requires: [A.3-15]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.5.1.6.4: synchronization is accomplished "By use of
      *> the SYNCHRONIZED clause." Which boundaries there are is the
      *> implementor's (§2023:13.18.55), so no boundary is shown. The
      *> clause is written in its three forms, SYNCHRONIZED,
      *> SYNCHRONIZED LEFT and SYNCHRONIZED RIGHT, for elementary items
      *> between items that are not synchronized and in a table. Each
      *> synchronized item holds its value, takes part in arithmetic,
      *> and leaves its neighbours as they are, wherever it is placed.
      *> Fails if the clause is refused, or if an item so placed shares
      *> storage with a neighbour or with another occurrence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BSYNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  C1 PIC X VALUE "A".
           05  N1 PIC S9(4) USAGE BINARY SYNCHRONIZED LEFT.
           05  C2 PIC X VALUE "B".
           05  N2 PIC S9(4) USAGE BINARY SYNCHRONIZED RIGHT.
           05  C3 PIC X VALUE "C".
           05  T OCCURS 3 TIMES.
               10  TC PIC X.
               10  TN PIC S9(4) USAGE BINARY SYNCHRONIZED.
       01  R PIC S9(4).
       01  E PIC -(4)9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 12 TO N1
           MOVE 30 TO N2
           MOVE 100 TO TN (1)
           MOVE 200 TO TN (2)
           MOVE 300 TO TN (3)
           MOVE "x" TO TC (1)
           MOVE "y" TO TC (2)
           MOVE "z" TO TC (3)
           DISPLAY C1 C2 C3 TC (1) TC (2) TC (3)
           ADD N1 TO N2
           MOVE N2 TO E
           DISPLAY E
           SUBTRACT TN (3) FROM N1 GIVING R
           MOVE R TO E
           DISPLAY E
           ADD TN (1) TN (2) TN (3) GIVING R
           MOVE R TO E
           DISPLAY E
           DISPLAY C1 C2 C3 TC (1) TC (2) TC (3)
           STOP RUN.
