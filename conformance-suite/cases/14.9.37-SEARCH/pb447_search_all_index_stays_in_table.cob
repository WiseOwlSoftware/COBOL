      *>--- conformance-case
      *> id: pb447_search_all_index_stays_in_table
      *> rules: [GR-14.9.37.4-9, DOC-A.1-170, 2014-GR-14.9.34.3-9,
      *>    2014-DOC-A.1-151, 2002-GR-14.8.34.3-9]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> ISO §2023:14.9.37.4 — WHERE EACH SEARCH FORMAT LEAVES ITS SEARCH
      *> INDEX. The standard writes the scan twice and the two texts
      *> disagree, so this program asserts BOTH, in one run, at the
      *> edition both formats already existed in (kb/Work PB447).
      *>
      *> A — Format 2, unsuccessful. GR9: "At no time is it set to a
      *>     value that exceeds the value that corresponds to the last
      *>     element of the table or is less than the value that
      *>     corresponds to the first element of the table." The same
      *>     rule ends "the final setting of the search index is
      *>     undefined", so the program asserts the RANGE and not a
      *>     particular occurrence — being inside the table is the
      *>     promise; which occurrence is not.
      *> B — Format 1, unsuccessful. GR4: "the search index is
      *>     incremented by one occurrence number. The process is then
      *>     repeated using the new index setting unless the new value
      *>     for the search index corresponds to a table element
      *>     outside the permissible range of occurrence values." The
      *>     new value is formed and then judged, so the index ends at
      *>     6 over five occurrences — determined, and pinned exactly.
      *> C — Format 2 over an occurs-depending table. §2023:13.18.38.4 GR7
      *>     makes the CURRENT count the last element, so GR9's bound
      *>     is 3 here although storage for 5 exists.
      *> D — Format 2, successful. GR1 a): the index "remains set at
      *>     the occurrence number that caused a WHEN condition to be
      *>     satisfied"; one occurrence holds 5, so GR7's "undefined
      *>     which one" does not arise.
      *> E, F — As A, with a value below every key and one above every
      *>     key: the search ends at the first or the last element and
      *>     does not go beyond it.
      *> G, H — As D, with the key of the first and of the last element.
      *>     A search that never tests an end of the table is at end.
      *> I, L — §2023:13.18.38.4 GR7 as in C: 7 is the key of the element
      *>     4. While the count is 3 that element is no part of the
      *>     table and the search is at end; while it is 5, 7 is found.
      *>     A search up to the maximum of 5 finds it both times.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB447IX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N  PIC 99.
       01 C  PIC 9 VALUE 3.
       01 T.
          05 EL OCCURS 5 TIMES
             ASCENDING KEY IS K INDEXED BY KX.
             10 K PIC 9.
       01 U.
          05 EY OCCURS 1 TO 5 TIMES DEPENDING ON C
             ASCENDING KEY IS J INDEXED BY JX.
             10 J PIC 9.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1 TO K (1).
           MOVE 3 TO K (2).
           MOVE 5 TO K (3).
           MOVE 7 TO K (4).
           MOVE 9 TO K (5).
           MOVE 1 TO J (1).
           MOVE 3 TO J (2).
           MOVE 5 TO J (3).
           SEARCH ALL EL
               AT END SET N TO KX
                   IF N >= 1 AND N <= 5
                       DISPLAY "A=IN-RANGE"
                   ELSE
                       MOVE N TO N-E
                       DISPLAY "A=OUT-OF-RANGE " N-E
                   END-IF
               WHEN K (KX) = 4
                   DISPLAY "A=FOUND"
           END-SEARCH.
           SET KX TO 1.
           SEARCH EL
               AT END SET N TO KX
                   MOVE N TO N-E
                   DISPLAY "B=" N-E
               WHEN K (KX) = 4
                   DISPLAY "B=FOUND"
           END-SEARCH.
           SEARCH ALL EY
               AT END SET N TO JX
                   IF N >= 1 AND N <= C
                       DISPLAY "C=IN-RANGE"
                   ELSE
                       MOVE N TO N-E
                       DISPLAY "C=OUT-OF-RANGE " N-E
                   END-IF
               WHEN J (JX) = 4
                   DISPLAY "C=FOUND"
           END-SEARCH.
           SEARCH ALL EL
               AT END DISPLAY "D=ATEND"
               WHEN K (KX) = 5
                   SET N TO KX
                   MOVE N TO N-E
                   DISPLAY "D=" N-E
           END-SEARCH.
           SEARCH ALL EL
               AT END SET N TO KX
                   IF N >= 1 AND N <= 5
                       DISPLAY "E=IN-RANGE"
                   ELSE
                       MOVE N TO N-E
                       DISPLAY "E=OUT-OF-RANGE " N-E
                   END-IF
               WHEN K (KX) = 0
                   DISPLAY "E=FOUND"
           END-SEARCH.
           SEARCH ALL EL
               AT END SET N TO KX
                   IF N >= 1 AND N <= 5
                       DISPLAY "F=IN-RANGE"
                   ELSE
                       MOVE N TO N-E
                       DISPLAY "F=OUT-OF-RANGE " N-E
                   END-IF
               WHEN K (KX) = 10
                   DISPLAY "F=FOUND"
           END-SEARCH.
           SEARCH ALL EL
               AT END DISPLAY "G=ATEND"
               WHEN K (KX) = 1
                   SET N TO KX
                   MOVE N TO N-E
                   DISPLAY "G=" N-E
           END-SEARCH.
           SEARCH ALL EL
               AT END DISPLAY "H=ATEND"
               WHEN K (KX) = 9
                   SET N TO KX
                   MOVE N TO N-E
                   DISPLAY "H=" N-E
           END-SEARCH.
           MOVE 5 TO C.
           PERFORM FILL-4-5.
           MOVE 3 TO C.
           SEARCH ALL EY
               AT END DISPLAY "I=ATEND"
               WHEN J (JX) = 7
                   DISPLAY "I=FOUND"
           END-SEARCH.
           MOVE 5 TO C.
           PERFORM FILL-4-5.
           SEARCH ALL EY
               AT END DISPLAY "L=ATEND"
               WHEN J (JX) = 7
                   DISPLAY "L=FOUND"
           END-SEARCH.
           STOP RUN.
       FILL-4-5.
           MOVE 7 TO J (4).
           MOVE 9 TO J (5).
