      *>--- conformance-case
      *> id: search_index_condition_runs_the_declarative
      *> rules: [2002-GR-14.8.34.3-1, 2014-GR-14.9.34.3-1, 2002-SR-13.16.36.2-7, 2014-SR-13.18.38.2-7]
      *> accept: [2002, 2014]
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2014:14.9.34.3 GR1 b) 2. (§2002:14.8.34.3 GR1 the same): "If
      *> the AT END phrase is not specified and either the
      *> EC-RANGE-SEARCH-INDEX or EC-RANGE-SEARCH-NO-MATCH exception
      *> condition was raised during the execution of the SEARCH
      *> statement and an applicable declarative exists, control is
      *> transferred to that declarative and, if control is returned
      *> from that declarative control is transferred to the end of the
      *> SEARCH statement."
      *> The index has the occurrence number 3 when the table has 2
      *> elements, so EC-RANGE-SEARCH-INDEX is raised.
      *> Fails if only EC-RANGE-SEARCH-NO-MATCH leads to the
      *> declarative, or the condition is not raised.
       >>TURN EC-RANGE-SEARCH-INDEX CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCHIDCL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CNT PIC 9 VALUE 5.
       01  ST  PIC X(21) VALUE SPACES.
       01  TAB.
           05  ENT PIC X OCCURS 1 TO 5 TIMES
                   DEPENDING ON CNT INDEXED BY IX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE-SEARCH-INDEX.
       D-P.
           MOVE FUNCTION EXCEPTION-STATUS TO ST
           DISPLAY "DECLARATIVE " ST.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE "ABCDE" TO TAB
           SET IX TO 3
           MOVE 2 TO CNT
           SEARCH ENT
               WHEN ENT (IX) = "C" DISPLAY "FOUND"
           END-SEARCH
           DISPLAY "AFTER"
           STOP RUN.
