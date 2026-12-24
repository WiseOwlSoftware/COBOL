      *>--- conformance-case
      *> id: synchronized_items_share_no_position
      *> rules: [2002-SR-13.16.53.2-1, 2002-GR-13.16.53.3-1]
      *> accept: [2002]
      *> requires: [A.3-15, A.3-23]
      *> source-format: fixed
      *>---
      *> §2002:13.16.53.2 SR1: elementary items of several usages
      *> take the clause, with no phrase, LEFT and RIGHT.
      *> §2002:13.16.53.3 GR1: "no other data item occupies any of
      *> the byte positions between the leftmost and rightmost
      *> natural boundaries delimiting this data item". Where the
      *> boundaries are, the implementor says; that nothing else is
      *> there shows in two ways, whatever they are. Every
      *> synchronized item, binary, packed-decimal or display, is
      *> written with the largest value its picture allows, which
      *> it can hold (§2002:13.16.58.3 GR4, GR10), and then its
      *> neighbours are written: each item keeps its own value.
      *> Then the neighbours are read back: they keep theirs.
      *> Fails if an item is placed over a part of its neighbour,
      *> or if a form of the clause is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYNCOWN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  X1 PIC X.
           05  B1 PIC S9(4) BINARY SYNCHRONIZED.
           05  X2 PIC X.
           05  B2 PIC S9(9) BINARY SYNC LEFT.
           05  X3 PIC X(3).
           05  B3 PIC S9(9) BINARY SYNC RIGHT.
           05  X4 PIC X.
           05  P1 PIC S9(5) PACKED-DECIMAL SYNCHRONIZED RIGHT.
           05  X5 PIC X.
           05  D1 PIC 9(3) SYNCHRONIZED LEFT.
           05  X6 PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 9999 TO B1
           MOVE -999999999 TO B2
           MOVE 999999999 TO B3
           MOVE -99999 TO P1
           MOVE 999 TO D1
           MOVE "A" TO X1 MOVE "B" TO X2 MOVE "CDE" TO X3
           MOVE "F" TO X4 MOVE "G" TO X5 MOVE "H" TO X6
           IF B1 = 9999
               DISPLAY "B1 KEPT"
           ELSE
               DISPLAY "WRONG: B1 KEPT"
           END-IF
           IF B2 = -999999999
               DISPLAY "B2 KEPT"
           ELSE
               DISPLAY "WRONG: B2 KEPT"
           END-IF
           IF B3 = 999999999
               DISPLAY "B3 KEPT"
           ELSE
               DISPLAY "WRONG: B3 KEPT"
           END-IF
           IF P1 = -99999
               DISPLAY "P1 KEPT"
           ELSE
               DISPLAY "WRONG: P1 KEPT"
           END-IF
           IF D1 = 999
               DISPLAY "D1 KEPT"
           ELSE
               DISPLAY "WRONG: D1 KEPT"
           END-IF
           MOVE -1 TO B1 B2 B3 P1
           MOVE 0 TO D1
           DISPLAY X1 X2 X3 X4 X5 X6
           STOP RUN.
