      *>--- conformance-case
      *> id: l1_search_varying_unsuccessful_step
      *> rules: [GR-14.9.37.4-3, GR-14.9.37.4-4, 2014-GR-14.9.34.3-3,
      *>    2014-GR-14.9.34.3-4, 2002-GR-14.8.34.3-3,
      *>    2002-GR-14.8.34.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.37.4 GR4 (§2014:14.9.34.3 GR4, §2002:14.8.34.3 GR4):
      *> "If none of the conditions is satisfied, the search index is
      *> incremented by one occurrence number. The process is then
      *> repeated using the new index setting unless the new value for
      *> the search index corresponds to a table element outside the
      *> permissible range": the increment comes first and the NEW value
      *> is tested. A search of five elements from occurrence 1 with no
      *> match has five failed evaluations and five increments, the
      *> fifth to occurrence 6, which ends the search.
      *> GR3 b) (the same number in each edition): identifier-2 of the
      *> VARYING phrase is incremented with the search index.
      *> A: an integer item goes from 20 to 25. The search index stands
      *>    one past the last element: SET ... DOWN BY 1 gives 5.
      *> B: an index data item, set from the index at occurrence 1, holds
      *>    what the index held, 6: back in the index and down by 1, 5.
      *>    The index was set to 1 in between.
      *> Fails (24, 4, 4) if the range is tested before the increment.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SRVUS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-T.
          05 WS-E PIC 9 OCCURS 5 TIMES INDEXED BY IX1.
       01 WS-N PIC 9(2) VALUE 0.
       01 WS-D USAGE IS INDEX.
       01 WS-B PIC 9 VALUE 0.
       01 WS-NE PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1 TO WS-E (1).
           MOVE 2 TO WS-E (2).
           MOVE 3 TO WS-E (3).
           MOVE 4 TO WS-E (4).
           MOVE 5 TO WS-E (5).
           MOVE 20 TO WS-N.
           SET IX1 TO 1.
           SEARCH WS-E VARYING WS-N
               AT END DISPLAY "A AT END"
               WHEN WS-E (IX1) = 8
                   DISPLAY "A FOUND"
           END-SEARCH.
           MOVE WS-N TO WS-NE.
           DISPLAY "A ITEM " WS-NE.
           SET IX1 DOWN BY 1.
           SET WS-B TO IX1.
           MOVE WS-B TO WS-NE.
           DISPLAY "A INDEX LESS 1 " WS-NE.
           SET IX1 TO 1.
           SET WS-D TO IX1.
           SEARCH WS-E VARYING WS-D
               AT END DISPLAY "B AT END"
               WHEN WS-E (IX1) = 8
                   DISPLAY "B FOUND"
           END-SEARCH.
           SET IX1 TO 1.
           SET IX1 TO WS-D.
           SET IX1 DOWN BY 1.
           SET WS-B TO IX1.
           MOVE WS-B TO WS-NE.
           DISPLAY "B ITEM LESS 1 " WS-NE.
           STOP RUN.
