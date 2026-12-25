      *>--- conformance-case
      *> id: pb6721_move_corresponding_subscripted_group_interior_redefines
      *> rules: [GR-14.7.6-4, SR-14.9.25.3-13, 1985-GR-VI.6.4.3-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> ISO §2023:14.9.25.3 SR13 names the sending and receiving
      *>   operands of MOVE CORRESPONDING; §2023:14.7.6 identifies the
      *>   corresponding items among their subordinates. The sending
      *>   group G(2) is subscripted and holds an interior REDEFINES
      *>   class (B REDEFINES A); the pairs A1, A2 and C lie in or beside
      *>   that class, and B1 has no namesake in the receiver.
      *> Start: G(1) = "AB34YY", G(2) = "XY12ZZ".
      *> MOVE CORRESPONDING G(2) TO H gives A1 "XY", A2 "12", C "ZZ";
      *>   the same statement from the unsubscripted record S, whose
      *>   interior A/B class is the same, gives "PQ", "56", "WW".
      *> Each leg fails if a pair is not moved, or if it is read from the
      *>   wrong occurrence (G(1) would give "AB 34 YY").
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6721CORR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 G OCCURS 2.
             10 A.
                15 A1 PIC X(2).
                15 A2 PIC X(2).
             10 B REDEFINES A.
                15 B1 PIC X(4).
             10 C PIC X(2).
       01 S.
          05 A.
             10 A1 PIC X(2).
             10 A2 PIC X(2).
          05 B REDEFINES A.
             10 B1 PIC X(4).
          05 C PIC X(2).
       01 H.
          05 A.
             10 A1 PIC X(2).
             10 A2 PIC X(2).
          05 C PIC X(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AB34YY" TO G(1).
           MOVE "XY12ZZ" TO G(2).
           MOVE CORRESPONDING G(2) TO H.
           DISPLAY A1 OF H " " A2 OF H " " C OF H.
           MOVE "PQ56WW" TO S.
           MOVE CORRESPONDING S TO H.
           DISPLAY A1 OF H " " A2 OF H " " C OF H.
           STOP RUN.
