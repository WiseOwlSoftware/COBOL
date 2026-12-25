      *>--- conformance-case
      *> id: suite14_perform_varying_index_range
      *> rules: [GR-14.6.13.1.6-T13.109, 2014-GR-14.6.12.1.5-T14.84,
      *>    2002-GR-14.5.12.1.5-T14.73, 2002-GR-13.16.36.3-2]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.5 Table 14 row 84: "EC-RANGE-INDEX | Fatal |
      *> Index set outside"
      *> The PERFORM statement adds 10 ** 18 - 1 to the index up to
      *> forty times. The implementor defines the range of an index; no
      *> index of a table of three occurrences holds 4 times 10 ** 19,
      *> so the fatal condition exists before the statement ends.
       >>TURN EC-RANGE-INDEX CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WV4ZNQ2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 3 TIMES INDEXED BY IX.
       01 BIG PIC 9(18) VALUE 999999999999999999.
       01 N PIC 99 VALUE 0.
       01 ST PIC X(31).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE-INDEX.
       D-P.
           MOVE FUNCTION EXCEPTION-STATUS TO ST
           DISPLAY ST.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           PERFORM VARYING IX FROM 1 BY BIG UNTIL N > 40
               ADD 1 TO N
           END-PERFORM
           DISPLAY "NOT RAISED"
           STOP RUN.
