*>--- conformance-case
*> id: search_all_with_an_ascending_and_a_descending_key
*> rules: [GR-14.9.37.4-5]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:14.9.37.4 GR5 a): "The contents of each key data item referenced in the WHEN phrase shall be sequenced in the table
*> according to the ASCENDING or DESCENDING phrase associated with that key data item."
*> K1 is an ascending key and K2 a descending one. The five elements (K1, K2) are 1 9, 2 8, 2 5, 2 4 and 3 1: K1 ascends and K2
*> descends, each by itself too, so the condition holds and each search has one defined result. 2 8 is element 2 and 2 4 is
*> element 4, on the two sides of the middle; no element is 2 7, so the AT END phrase is executed.
*> A search that takes the direction of the first key for both goes from the middle, 2 5, to the wrong side for 8 and for 4 and
*> finds neither.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRCHMIX.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T.
    05 E OCCURS 5 TIMES ASCENDING KEY IS K1 DESCENDING KEY IS K2 INDEXED BY IX.
        10 K1 PIC 9.
        10 K2 PIC 9.
01 WANTED PIC 9.
01 N PIC 9.
01 N-X PIC X.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "1928252431" TO T
    MOVE 8 TO WANTED
    PERFORM FIND-IT
    MOVE 4 TO WANTED
    PERFORM FIND-IT
    MOVE 7 TO WANTED
    PERFORM FIND-IT
    STOP RUN.
FIND-IT.
    SEARCH ALL E
        AT END DISPLAY "NOT FOUND"
        WHEN K1 (IX) = 2 AND K2 (IX) = WANTED
            SET N TO IX
            MOVE N TO N-X
            DISPLAY "ELEMENT " N-X
    END-SEARCH.
