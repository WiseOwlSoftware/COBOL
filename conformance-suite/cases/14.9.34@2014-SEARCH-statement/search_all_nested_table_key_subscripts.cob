      *>--- conformance-case
      *> id: search_all_nested_table_key_subscripts
      *> rules: [2014-SR-14.9.34.2-6]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> §2014:14.9.34.2 SR6: "Data-name-1 and all repetitions of
      *> data-name-2 shall be subscripted by the first index-name
      *> associated with identifier-1 along with any subscripts
      *> required to uniquely identify the data item". ENT is a table
      *> in each ROW-T, so its key KY needs the subscript of the row
      *> before the index-name IX. Both rows hold an entry with the
      *> key 5; the text beside it tells the row. SEARCH ALL ENT
      *> searches the row that RX gives. Fails if the subscript of the
      *> row is refused, or if the row searched is not the one of RX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X5SAN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL VALUE "1A3B5C7D2E5F6G9H".
           05  ROW-T OCCURS 2 TIMES INDEXED BY RX.
               10  ENT OCCURS 4 TIMES
                       ASCENDING KEY IS KY INDEXED BY IX.
                   15  KY PIC 9.
                   15  TX PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM SEARCH-ROW VARYING RX FROM 1 BY 1 UNTIL RX > 2.
           STOP RUN.
       SEARCH-ROW.
           SEARCH ALL ENT
               AT END DISPLAY "NO 5"
               WHEN KY (RX, IX) = 5
                   DISPLAY "5 BESIDE " TX (RX, IX)
           END-SEARCH.
           SEARCH ALL ENT
               AT END DISPLAY "NO 9"
               WHEN KY (RX, IX) = 9
                   DISPLAY "9 BESIDE " TX (RX, IX)
           END-SEARCH.
