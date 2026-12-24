*>--- conformance-case
*> id: pb4531_search_varying_integer_incremented
*> rules: [GR-14.9.37.4-3, GR-14.9.37.4-4, 2014-GR-14.9.34.3-3, 2014-GR-14.9.34.3-4]
*> accept: {from: 2014}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB4531, PB4613. Fails on the fault that record is of: SEARCH ... VARYING integer-item stores the occurrence number
*> instead of incrementing the item.
*> §2023:14.9.37.4 3) b) 2.: "If identifier-2 references an integer data item, that data item is incremented by the value one
*> at the same time as the search index is incremented." The search starts at occurrence 2 (§2023:14.9.37.4 4), "starting
*> from the occurrence number that corresponds to the value of the search index"); the WHEN is false at 2 and 3 and true at
*> 4, so the search index is incremented twice and N goes 10, 11, 12. The rule is in the 2014 edition.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4531FN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T VALUE "ABCDE".
   05 E PIC X OCCURS 5 TIMES INDEXED BY X.
01 N PIC 99.
PROCEDURE DIVISION.
    SET X TO 2
    MOVE 10 TO N
    SEARCH E VARYING N
        AT END DISPLAY "NOT FOUND"
        WHEN E (X) = "D"
            DISPLAY "FOUND D, N = " N
    END-SEARCH
    STOP RUN.
