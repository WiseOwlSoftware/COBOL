*>--- conformance-case
*> id: w70c_pb1174_table_sort_dynamic_capacity
*> rules: [GR-14.9.40.4-18, GR-14.9.40.4-20, 2014-GR-14.9.36.3-20]
*> accept: {from: 2014}
*> requires: [A.4.4]
*> source-format: free
*>---
      *> kb/Work PB1174 (sibling sweep) — THE FORMAT-2 TABLE SORT OF A DYNAMIC-CAPACITY TABLE.
      *>
      *> THE RULES, --check validated:
      *>   cite.py --check 14.9.40.3 "Data-name-2 shall have an OCCURS clause in its data description entry"
      *>     -> OK §2023:14.9.40.3 SR13 — an OCCURS DYNAMIC clause (§2023:13.18.38 Format 4) IS an OCCURS clause, so the
      *>     table is a legal data-name-2. The pre-PB1174 binder asked for a FIXED integer and refused it
      *>     (COBOL1757 "neither a SELECTed/SD file nor an OCCURS table").
      *>   cite.py --check 14.9.40.4 "The number of occurrences of table elements referenced by data-name-2 is
      *>     determined by the rules in the OCCURS clause" -> OK §2023:14.9.40.4 GR20 — for a dynamic-capacity table
      *>     that is its CURRENT capacity (§2023:8.5.1.9.1), never the store behind it.
      *> Dynamic-capacity tables came with COBOL 2014, where §2014:14.9.36.3 GR20 is the same rule.
      *>
      *> WHY EACH LEG CAN FAIL:
      *>   1  Capacity 3 after three receiving references -> 10 20 30 (ascending), CAPACITY still 3: the sort
      *>      neither grows nor shrinks the table.
      *>   2  DESCENDING over the same three               -> 30 20 10.
      *>   3  A fourth occurrence created by R(4) = 25 and sorted ASCENDING -> 10 20 25 30, capacity 4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W70CDYNSRT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 R PIC 99 OCCURS DYNAMIC CAPACITY IN RCAP FROM 1 TO 9.
01  R-CAP PIC Z9.
01  R-E1 PIC Z9.
01  R-E2 PIC Z9.
01  R-E3 PIC Z9.
01  R-E4 PIC Z9.
       PROCEDURE DIVISION.
           MOVE 30 TO R(1) MOVE 10 TO R(2) MOVE 20 TO R(3)
           SORT R ASCENDING
           MOVE R (1) TO R-E1
           MOVE R (2) TO R-E2
           MOVE R (3) TO R-E3
           MOVE RCAP TO R-CAP
           DISPLAY "1 " R-CAP " " R-E1 " " R-E2 " " R-E3
           SORT R DESCENDING
           MOVE R (1) TO R-E1
           MOVE R (2) TO R-E2
           MOVE R (3) TO R-E3
           DISPLAY "2 " R-E1 " " R-E2 " " R-E3
           MOVE 25 TO R(4)
           SORT R ASCENDING
           MOVE R (1) TO R-E1
           MOVE R (2) TO R-E2
           MOVE R (3) TO R-E3
           MOVE R (4) TO R-E4
           MOVE RCAP TO R-CAP
           DISPLAY "3 " R-CAP " " R-E1 " " R-E2 " " R-E3 " " R-E4
           STOP RUN.
