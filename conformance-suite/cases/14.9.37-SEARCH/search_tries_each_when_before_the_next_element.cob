*>--- conformance-case
*> id: search_tries_each_when_before_the_next_element
*> rules: [2002-GR-14.8.34.3-4, 2014-GR-14.9.34.3-4, GR-14.9.37.4-4]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.37.4 GR4 (§2014:14.9.34.3 GR4, §2002:14.8.34.3 GR4): the conditions are evaluated "in the order they
*> are written. If none of the conditions is satisfied, the search index is incremented by one occurrence number",
*> and the process is repeated. Element 1 satisfies neither condition, and element 2 the second one, before element
*> 3, which satisfies the first, is reached. A compiler that searches the whole table for the first WHEN phrase and
*> then for the second shows FIRST 3.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRCHEWHN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 V PIC X(3) VALUE "ABC".
01 TBL REDEFINES V.
   05 T PIC X OCCURS 3 TIMES INDEXED BY IX.
01 N PIC 9.
01 NX PIC X.
PROCEDURE DIVISION.
MAIN-P.
    SET IX TO 1
    SEARCH T
        AT END DISPLAY "AT END"
        WHEN T (IX) = "C"
            SET N TO IX
            MOVE N TO NX
            DISPLAY "FIRST " NX
        WHEN T (IX) = "B"
            SET N TO IX
            MOVE N TO NX
            DISPLAY "SECOND " NX
    END-SEARCH
    STOP RUN.
