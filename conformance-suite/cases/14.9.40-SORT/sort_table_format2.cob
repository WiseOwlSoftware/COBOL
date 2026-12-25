*>--- conformance-case
*> id: sort_table_format2
*> rules: [GR-14.9.40.4-23, GR-14.9.40.4-24, 2002-GR-14.8.36.3-22,
*>    2014-SR-14.9.36.2-14, 2014-GR-14.9.36.3-20, 2014-GR-14.9.36.3-23,
*>    2014-GR-14.9.36.3-24, 2002-GR-14.8.36.3-23, 2002-GR-14.8.36.3-19]
*> accept: [2002, 2014]
*> source-format: free
*>---
      *> ISO §2023:14.9.40 Format 2 — COBOL-2002 table SORT (sort a table in place). The "self-key" form sorts
      *> the elements of an OCCURS table on the elements themselves (ASCENDING/DESCENDING), with no input/
      *> output procedures or files. (Backfill regression test for the landed feature, DEVLOG 353.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SORTTBL2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ITM PIC 9(2) OCCURS 5 TIMES.
       01 I PIC 9.
       01  I-E PIC X.
       01  ITM-E1 PIC Z9.
       01  ITM-E2 PIC Z9.
       01  ITM-E3 PIC Z9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 30 TO ITM(1).
           MOVE 10 TO ITM(2).
           MOVE 50 TO ITM(3).
           MOVE 20 TO ITM(4).
           MOVE 40 TO ITM(5).
           SORT ITM ASCENDING.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
               MOVE I TO I-E
               MOVE ITM (I) TO ITM-E1
               DISPLAY "ASC" I-E "=" ITM-E1
           END-PERFORM.
           SORT ITM DESCENDING.
           MOVE ITM (1) TO ITM-E2
           MOVE ITM (5) TO ITM-E3
           DISPLAY "TOP=" ITM-E2 " BOT=" ITM-E3.
           STOP RUN.
