      *>--- conformance-case
      *> id: group_move_exceeds_the_expected_capacity
      *> rules: [GR-8.5.1.9.6-1, 2014-GR-8.5.1.6.3.6-1]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.4, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.9.6 GR1, §2014:8.5.1.6.3.6 GR1: "The nonfatal
      *> EC-BOUND-OVERFLOW exception condition shall exist when a
      *> dynamic-capacity table has an expected capacity and an
      *> operation causes this expected capacity to be exceeded. If the
      *> change in capacity was implicit and the expected capacity had
      *> already been exceeded before the operation, no exception shall
      *> exist."
      *> The operation is the MOVE of a group, which "recreates or
      *> overwrites the receiving table with a copy of the sending
      *> table" (§2023:14.6.9.2, §2014:8.5.1.6.3.5.1); no statement
      *> creates an element of T by a subscript. The expected capacity
      *> of T is 3, and S has none.
      *> S has 3 elements: T reaches 3 and does not exceed it. S has 5:
      *> T exceeds 3, the declarative runs, and its RESUME AT NEXT
      *> STATEMENT lets the operation continue, so the capacity is 5.
      *> The same MOVE again finds 3 exceeded already: no exception.
      *> Fails if only the creation of an element by a subscript is
      *> checked (no OVERFLOW), or if a MOVE that reaches 3 or finds 5
      *> raises the exception too.
       >>TURN EC-BOUND-OVERFLOW CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GMOVEXC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S.
          05 SE PIC 9(3) OCCURS DYNAMIC CAPACITY IN CS.
       01 T.
          05 TE PIC 9(3) OCCURS DYNAMIC CAPACITY IN CT FROM 1 TO 3.
       01 E PIC Z9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       OVER-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-OVERFLOW.
       OVER-P.
           DISPLAY "OVERFLOW"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE 11 TO SE (1)
           MOVE 12 TO SE (2)
           MOVE 13 TO SE (3)
           DISPLAY "MOVE OF 3"
           MOVE S TO T
           MOVE CT TO E
           DISPLAY "CAPACITY " E
           MOVE TE (3) TO E
           DISPLAY "LAST " E
           MOVE 14 TO SE (4)
           MOVE 15 TO SE (5)
           DISPLAY "MOVE OF 5"
           MOVE S TO T
           MOVE CT TO E
           DISPLAY "CAPACITY " E
           MOVE TE (5) TO E
           DISPLAY "LAST " E
           DISPLAY "MOVE OF 5 AGAIN"
           MOVE S TO T
           MOVE CT TO E
           DISPLAY "CAPACITY " E
           STOP RUN.
