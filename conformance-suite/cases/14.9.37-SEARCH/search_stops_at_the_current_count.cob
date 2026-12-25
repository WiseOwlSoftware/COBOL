      *>--- conformance-case
      *> id: search_stops_at_the_current_count
      *> rules: [GR-14.9.37.4-4, 2014-GR-14.9.34.3-4,
      *>    2002-GR-14.8.34.3-4]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:14.9.37.4 GR4: "The number of occurrences of
      *> identifier-1, the last of which is permissible, is specified
      *> in the OCCURS clause." The table has 1 to 5 occurrences
      *> depending on N, and N is 3 when it is searched: the third
      *> occurrence is found, a serial search for the content of the
      *> fourth ends without a match, and one that starts at the fourth
      *> is unsuccessful at once. Fails if the maximum of the OCCURS
      *> clause is taken for the highest permissible occurrence.
       >>TURN EC-RANGE-SEARCH-INDEX CHECKING ON
       >>TURN EC-RANGE-SEARCH-NO-MATCH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCHCNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 5.
       01  T.
           05  E OCCURS 1 TO 5 TIMES DEPENDING ON N
                   INDEXED BY IX.
               10  K PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "12345" TO T.
           MOVE 3 TO N.
           SET IX TO 1.
           SEARCH E
               AT END DISPLAY "NO 3"
               WHEN K (IX) = 3 DISPLAY "3 FOUND"
           END-SEARCH.
           SET IX TO 1.
           SEARCH E
               AT END DISPLAY "END " FUNCTION EXCEPTION-STATUS
               WHEN K (IX) = 4 DISPLAY "4 FOUND"
           END-SEARCH.
           SET IX TO 4.
           SEARCH E
               AT END DISPLAY "END " FUNCTION EXCEPTION-STATUS
               WHEN K (IX) = 4 DISPLAY "4 FOUND FROM 4"
           END-SEARCH.
           STOP RUN.
