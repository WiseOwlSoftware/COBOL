      *>--- conformance-case
      *> id: strong14_tables_correspond_by_position_not_order
      *> rules: [2014-GR-8.5.1.9.1-p2, GR-8.5.1.12.2-p2]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2014:8.5.1.9.1 (§2023:8.5.1.12.2): "Two tables correspond if
      *> at least one of them is a dynamic-capacity table and they
      *> occupy the same relative byte positions within their groups".
      *> The table is the third item of GA, the second of GB and the
      *> fourth of GC, and it begins at the fifth character in all
      *> three. So the tables correspond, and the moves are moves of a
      *> table to a table. A compiler that pairs the items of the
      *> groups by their order finds an elementary item where the table
      *> is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CPO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GA.
           05 A1 PIC X(1) VALUE "p".
           05 A2 PIC X(3) VALUE "qrs".
           05 TA PIC X(2) OCCURS DYNAMIC CAPACITY IN CA FROM 1.
       01 GB.
           05 B1 PIC X(4).
           05 TB PIC X(2) OCCURS DYNAMIC CAPACITY IN CB FROM 1.
       01 GC.
           05 C1 PIC X(2).
           05 C2 PIC X(1).
           05 C3 PIC X(1).
           05 TC PIC X(2) OCCURS 3 TIMES.
       01 N PIC 9.
       01 NX PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "aa" TO TA (1)
           MOVE "bb" TO TA (2)
           MOVE GA TO GB
           MOVE CB TO N
           MOVE N TO NX
           DISPLAY B1 " " NX " " TB (1) " " TB (2)
           IF GA = GB DISPLAY "EQUAL" ELSE DISPLAY "UNEQUAL" END-IF
           MOVE GB TO GC
           DISPLAY C1 " " C2 " " C3 " " TC (1) " " TC (2) " ["
               TC (3) "]"
           MOVE "cc" TO TC (3)
           MOVE GC TO GA
           MOVE CA TO N
           MOVE N TO NX
           DISPLAY A1 " " A2 " " NX " " TA (1) " " TA (2) " " TA (3)
           STOP RUN.
