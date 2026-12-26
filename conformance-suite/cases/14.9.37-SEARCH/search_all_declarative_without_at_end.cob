      *>--- conformance-case
      *> id: search_all_declarative_without_at_end
      *> rules: [GR-14.9.37.4-1, 2002-GR-14.8.34.3-1,
      *>    2014-GR-14.9.34.3-1]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:14.9.37.4 GR1 b), for SEARCH ALL (format 2). The keys
      *> 1, 3 and 5 are in ascending order and none is 4, so the
      *> search is unsuccessful and EC-RANGE-SEARCH-NO-MATCH, whose
      *> checking is on, is raised.
      *> GR1 b) 2.: "If the AT END phrase is not specified and either
      *> the EC-RANGE-SEARCH-INDEX or EC-RANGE-SEARCH-NO-MATCH
      *> exception condition was raised during the execution of the
      *> SEARCH statement and an applicable exception processing
      *> statement associated with that exception condition exists",
      *> that statement gets control, here the declarative,
      *> and then the end of the SEARCH statement: USE NO-MATCH, END 1.
      *> GR1 b) 1.: with AT END, imperative-statement-1 gets control
      *> and the declarative does not: AT END, END 2.
      *> Fails if SEARCH ALL does not execute the declarative, or does
      *> so beside the AT END phrase.
       >>TURN EC-RANGE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCHALLD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC X(3) VALUE "135".
       01 T REDEFINES V.
          05 E OCCURS 3 TIMES ASCENDING KEY IS K INDEXED BY I.
             10 K PIC 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       USE-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE-SEARCH-NO-MATCH.
       USE-P.
           DISPLAY "USE NO-MATCH".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           SEARCH ALL E
               WHEN K (I) = 4 DISPLAY "BAD"
           END-SEARCH
           DISPLAY "END 1"
           SEARCH ALL E
               AT END DISPLAY "AT END"
               WHEN K (I) = 4 DISPLAY "BAD"
           END-SEARCH
           DISPLAY "END 2"
           STOP RUN.
