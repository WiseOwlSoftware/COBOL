      *>--- conformance-case
      *> id: fn85-spread-of-one-occurrence
      *> rules: [1989-RV-A.2.41.4-3, 1989-RV-A.2.45.4-3,
      *>    1989-RV-A.2.41.4-2, 1989-RV-A.2.45.4-2]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1989:A.2.41.4 RV3 and §1989:A.2.45.4 RV3: "if the argument-1
      *> series consists of all variable occurrence data items and the
      *> total number of occurrences for all of them is one, the
      *> returned value is zero." The table has the values 5 and 1.
      *> With two occurrences their mean is 3, so the variance is (4 +
      *> 4) / 2 = 4 and the standard deviation 2; with one occurrence
      *> both are 0. Fails if the occurrences beyond the first one are
      *> counted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85AF05.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-SIZE     PIC 9 VALUE 2.
       01  WS-RESULT   PIC 9.9.
       01  WS-TABLE.
           02  WS-ITEM PIC 9 OCCURS 1 TO 4
               DEPENDING ON WS-SIZE.
       PROCEDURE DIVISION.
       P-1.
           MOVE 5 TO WS-ITEM (1)
           MOVE 1 TO WS-ITEM (2)
           DISPLAY "TWO OCCURRENCES"
           PERFORM SHOW-SPREAD
           MOVE 1 TO WS-SIZE
           DISPLAY "ONE OCCURRENCE"
           PERFORM SHOW-SPREAD
           STOP RUN.
       SHOW-SPREAD.
           COMPUTE WS-RESULT ROUNDED =
               FUNCTION VARIANCE (WS-ITEM (ALL))
           DISPLAY "VARIANCE           " WS-RESULT
           COMPUTE WS-RESULT ROUNDED =
               FUNCTION STANDARD-DEVIATION (WS-ITEM (ALL))
           DISPLAY "STANDARD-DEVIATION " WS-RESULT.
