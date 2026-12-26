*>--- conformance-case
*> id: search_condition_handled_by_a_when_phrase
*> rules: [GR-14.9.37.4-1]
*> accept: {from: 2023}
*> requires: [A.3-46]
*> source-format: free
*>---
*> §2023:14.9.37.4 GR1b2: without the AT END phrase, when EC-RANGE-SEARCH-INDEX or EC-RANGE-SEARCH-NO-MATCH was
*> raised and "an applicable exception processing statement associated with that exception condition exists,
*> control is transferred according to the rules for that statement, and if control is returned from that
*> statement, control is transferred to the end of the SEARCH statement". Here that statement is an
*> exception-checking PERFORM, whose WHEN phrases enable the checking (§2023:14.9.28.4 GR14). Both conditions are
*> nonfatal, so the statement after the SEARCH statement runs (§2023:14.9.28.4 GR20). No element is 9 (NO MATCH);
*> then the index starts above the table (INDEX). A compiler that looks for a USE declarative alone shows the AFTER
*> lines without the two.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRCHWHEN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T.
   05 E PIC 9 OCCURS 3 TIMES INDEXED BY I.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "123" TO T
    PERFORM
        SET I TO 1
        SEARCH E WHEN E (I) = 9 DISPLAY "BAD" END-SEARCH
        DISPLAY "AFTER 1"
        SET I TO 4
        SEARCH E WHEN E (I) = 1 DISPLAY "BAD" END-SEARCH
        DISPLAY "AFTER 2"
    WHEN EC-RANGE-SEARCH-NO-MATCH
        DISPLAY "NO MATCH"
    WHEN EC-RANGE-SEARCH-INDEX
        DISPLAY "INDEX"
    END-PERFORM
    DISPLAY "END"
    STOP RUN.
