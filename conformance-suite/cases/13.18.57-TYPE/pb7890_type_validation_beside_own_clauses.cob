      *>--- conformance-case
      *> id: pb7890_type_validation_beside_own_clauses
      *> rules: [GR-13.18.57.4-1, 2002-GR-13.16.55.3-1,
      *>    2014-GR-13.18.57.3-1, SR-13.16.3-14,
      *>    2002-SR-13.14.2-13, 2014-SR-13.16.2-14]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7890.
      *> §2023:13.16.3 SR14 admits CLASS, INVALID and the other
      *> validation clauses beside a TYPE clause, and §2023:13.18.57.4
      *> GR1 codes the type's own in place of the TYPE clause, so the
      *> entry has both sets: INVALID may be written several times
      *> (§2023:13.16.2) and each applies.
      *> DERIVATION: A is "ABCD" with J = K = 0: valid. J = 1 (its own
      *> INVALID): invalid. K = 1 (the type's): invalid. "AB1D" breaks
      *> its own CLASS ALPHABETIC: invalid. MEM, a member typed by a
      *> type inside a type, carries the 88 entry of the inner type: 15
      *> is invalid, 21 is not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7890B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 0.
       01 J PIC 9 VALUE 0.
       01 T TYPEDEF PIC X(4) INVALID WHEN K = 1.
       01 A INVALID WHEN J = 1 TYPE T CLASS ALPHABETIC.
       01 S PIC X VALIDATE-STATUS "E" WHEN ERROR FOR A.
       01 INNER TYPEDEF PIC 9(2).
          88 VALUES 10 THRU 20 ARE INVALID WHEN J = 0.
       01 OUTR TYPEDEF.
          05 MEM TYPE INNER.
          05 MEM2 TYPE INNER.
       01 R TYPE OUTR.
       01 RS.
          05 RS1 PIC X VALIDATE-STATUS "E" WHEN ERROR FOR MEM.
          05 RS2 PIC X VALIDATE-STATUS "E" WHEN ERROR FOR MEM2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCD" TO A
           VALIDATE A
           DISPLAY "[" S "]"
           MOVE 1 TO J
           VALIDATE A
           DISPLAY "[" S "]"
           MOVE 0 TO J
           MOVE 1 TO K
           VALIDATE A
           DISPLAY "[" S "]"
           MOVE 0 TO K
           MOVE "AB1D" TO A
           VALIDATE A
           DISPLAY "[" S "]"
           MOVE "1521" TO R
           VALIDATE R
           DISPLAY "[" RS "]"
           STOP RUN.
