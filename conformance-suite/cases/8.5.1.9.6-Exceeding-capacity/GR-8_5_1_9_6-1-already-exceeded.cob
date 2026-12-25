      *>--- conformance-case
      *> id: GR-8_5_1_9_6-1-already-exceeded
      *> rules: [GR-8.5.1.9.6-1, 2014-GR-8.5.1.6.3.6-1]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.4, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.9.6 GR1, §2014:8.5.1.6.3.6 GR1: "If the change in
      *> capacity was implicit and the expected capacity had already
      *> been exceeded before the operation, no exception shall exist."
      *> Derivation: the expected capacity is 2. The MOVE to E (3)
      *> exceeds it: the declarative runs. The capacity is 3 when the
      *> MOVE to E (5) begins: no exception. SET makes the capacity 1,
      *> so the MOVE to E (4) exceeds the expected capacity again.
      *> RESUME AT NEXT STATEMENT lets each operation go on, so the
      *> capacity becomes 3, 5 and 4.
      *> The table of F has no TO phrase, so it has no expected
      *> capacity (§2023:8.5.1.9.6 GR1: "when a dynamic-capacity table
      *> has an expected capacity"): the MOVE to F (9) makes its
      *> capacity 9 and no declarative runs. Fails if the minimum or
      *> the current capacity is taken for the expected one there.
       >>TURN EC-BOUND-OVERFLOW CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OVERTWO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E PIC X OCCURS DYNAMIC CAPACITY IN C FROM 1 TO 2.
       01  U.
           05  F PIC X OCCURS DYNAMIC CAPACITY IN D.
       01  N PIC 9 VALUE 0.
       01  N-E PIC 9-.
       01  C-E PIC Z9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       OVER-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-OVERFLOW.
       OVER-P.
           ADD 1 TO N
           MOVE N TO N-E
           DISPLAY "OVERFLOW " N-E
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE "P" TO E (3)
           MOVE C TO C-E
           DISPLAY "CAPACITY" C-E " " E (3)
           MOVE "Q" TO E (5)
           MOVE C TO C-E
           DISPLAY "CAPACITY" C-E " " E (5)
           SET C TO 1
           MOVE "R" TO E (4)
           MOVE C TO C-E
           DISPLAY "CAPACITY" C-E " " E (4)
           MOVE "S" TO F (9)
           MOVE D TO C-E
           DISPLAY "CAPACITY" C-E " " F (9)
           STOP RUN.
