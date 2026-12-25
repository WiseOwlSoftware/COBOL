*>--- conformance-case
*> id: search_outcomes
*> rules: [GR-14.9.37.4-1]
*> accept: {from: 2023}
*> requires: [A.3-46]
*> source-format: free
*>---
*> §2023:14.9.37.4 GR1: a) the index stays at the occurrence that satisfied WHEN; the subscripting of a WHEN phrase is evaluated
*> at each test (E2 (N), N varied by the search); a GO TO in imperative-statement-2 or in AT END leaves the statement; NEXT SENTENCE goes to the
*> next separator period; b) 1. AT END is taken ahead of the declarative although the condition is raised; b) 2. without it,
*> the declarative of EC-RANGE-SEARCH-NO-MATCH and of EC-RANGE-SEARCH-INDEX runs and control returns to the end of the SEARCH. Only
*> the index of identifier-1 and the VARYING item move: J and the enclosing RI keep their values.
>>TURN EC-RANGE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. SRCHGR1.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T.
   02 R OCCURS 2 TIMES INDEXED BY RI.
      03 E PIC 9 OCCURS 4 TIMES INDEXED BY I J.
01 T2 VALUE "abcdefgh".
   02 E2 PIC X OCCURS 8 TIMES.
01 N PIC 9.
01 D PIC 9.
PROCEDURE DIVISION.
DECLARATIVES.
U1 SECTION.
    USE AFTER EXCEPTION CONDITION EC-RANGE-SEARCH-NO-MATCH.
P1. DISPLAY "USE NO-MATCH".
U2 SECTION.
    USE AFTER EXCEPTION CONDITION EC-RANGE-SEARCH-INDEX.
P2. DISPLAY "USE INDEX".
END DECLARATIVES.
MAIN SECTION.
M.
    MOVE "12345678" TO T.
    SET RI TO 2. SET J TO 3. SET I TO 1.
    SEARCH E WHEN E(RI I) = 7 DISPLAY "FOUND" END-SEARCH.
    SET D TO I. DISPLAY "I=" D(1:1).
    SET D TO J. DISPLAY "J=" D(1:1).
    SET D TO RI. DISPLAY "RI=" D(1:1).
    MOVE 3 TO N. SET I TO 1.
    SEARCH E VARYING N WHEN E2(N) = "e" DISPLAY "N=" N(1:1) END-SEARCH.
    SET I TO 1.
    SEARCH E WHEN E(1 I) = 9 DISPLAY "BAD" END-SEARCH.
    DISPLAY "END 1".
    SET I TO 5.
    SEARCH E WHEN E(1 I) = 1 DISPLAY "BAD" END-SEARCH.
    DISPLAY "END 2".
    SET I TO 1.
    SEARCH E AT END DISPLAY "AT END" WHEN E(1 I) = 9 DISPLAY "BAD"
    END-SEARCH.
    SET I TO 1.
    SEARCH E AT END DISPLAY "BAD" WHEN E(1 I) = 2 NEXT SENTENCE.
    DISPLAY "SENTENCE".
    SET I TO 1.
    SEARCH E AT END DISPLAY "BAD" WHEN E(1 I) = 2 GO TO OUT-P
    END-SEARCH.
    DISPLAY "BAD".
OUT-P.
    SET D TO I. DISPLAY "OUT I=" D(1:1).
    SET I TO 1.
    SEARCH E AT END GO TO AE-P WHEN E(1 I) = 9 DISPLAY "BAD"
    END-SEARCH.
    DISPLAY "BAD".
AE-P.
    DISPLAY "AT END GONE".
    STOP RUN.
