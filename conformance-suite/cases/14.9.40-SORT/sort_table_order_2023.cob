*>--- conformance-case
*> id: sort_table_order_2023
*> rules: [GR-14.9.40.4-18, GR-14.9.40.4-20, SR-14.9.40.3-14]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:14.9.40.4 GR18: "The SORT statement sorts the table referenced by data-name-2 and presents the sorted table in
*> data-name-2 either in the order determined by the ASCENDING or DESCENDING phrases, if specified, or in the order
*> determined by the KEY phrase associated with data-name-2." The table's own KEY phrase is DESCENDING K1.
*> GR20: "The number of occurrences of table elements referenced by data-name-2 is determined by the rules in the OCCURS
*> clause": the DEPENDING ON item OCC holds it for TV.
*>   1 no KEY phrase in SORT: descending K1.  2 ASCENDING K2 of the statement.  3 DESCENDING K2.  4 TV with OCC = 3: the
*>   first three elements are sorted; the two above the count are undefined (§2023:13.18.38.4 GR7) and not shown.
*>   5 TV with OCC = 5 and all five elements stored again: all five.
*> Fails if the statement without a KEY phrase does not follow the table's, if the phrase of the statement gives way to the
*> table's, or if TV is sorted over its maximum size (or a fixed part of it) in leg 4.
IDENTIFICATION DIVISION.
PROGRAM-ID. SORTTBLORD23.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T.
   05 TE OCCURS 4 TIMES DESCENDING KEY IS K1.
      10 K1 PIC 9.
      10 K2 PIC 9.
      10 GAP PIC X VALUE SPACE.
01 OCC PIC 9.
01 TV.
   05 VE PIC 9 OCCURS 1 TO 5 TIMES DEPENDING ON OCC.
01 I PIC 9.
01 SHOWN PIC X(5).
PROCEDURE DIVISION.
MAIN-P.
    PERFORM FILL-T
    SORT TE
    DISPLAY "1 " T
    PERFORM FILL-T
    SORT TE ON ASCENDING KEY K2
    DISPLAY "2 " T
    PERFORM FILL-T
    SORT TE ON DESCENDING KEY K2
    DISPLAY "3 " T
    PERFORM FILL-V
    MOVE 3 TO OCC
    SORT VE ON ASCENDING KEY VE
    PERFORM SHOW-V
    DISPLAY "4 " SHOWN
    PERFORM FILL-V
    SORT VE ON ASCENDING KEY VE
    PERFORM SHOW-V
    DISPLAY "5 " SHOWN
    STOP RUN.
FILL-T.
    MOVE 2 TO K1 (1) MOVE 8 TO K2 (1)
    MOVE 4 TO K1 (2) MOVE 7 TO K2 (2)
    MOVE 1 TO K1 (3) MOVE 9 TO K2 (3)
    MOVE 3 TO K1 (4) MOVE 6 TO K2 (4).
FILL-V.
    MOVE 5 TO OCC
    MOVE 5 TO VE (1) MOVE 3 TO VE (2) MOVE 4 TO VE (3)
    MOVE 2 TO VE (4) MOVE 1 TO VE (5).
SHOW-V.
    MOVE SPACES TO SHOWN
    PERFORM VARYING I FROM 1 BY 1 UNTIL I > OCC
        MOVE VE (I) TO SHOWN (I:1)
    END-PERFORM.
