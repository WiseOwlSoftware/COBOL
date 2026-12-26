      *>--- conformance-case
      *> id: sum_addends_of_one_clause_are_added_at_their_own_times
      *> rules: [2002-GR-13.16.52.3-9, 2014-GR-13.18.54.3-9,
      *>    GR-13.18.54.4-9]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.52.3 GR9 (§2014:13.18.54.3 GR9, §2023:13.18.54.4
      *> GR9): "If the SUM clause specifies more than one addend, the
      *> result is the same as when all the addends were summed
      *> separately according to the above rules and the results added
      *> together." DA is an entry of the detail D1, so it is added
      *> when D1 is processed (GR7 a); B is not in the report section,
      *> so it is added at every GENERATE (GR7 c 1).
      *>   GENERATE D1  A 1  B 10
      *>   GENERATE D2  A 2  B 20
      *>   GENERATE D1  A 4  B 40
      *> DA gives 1 + 4, B gives 10 + 20 + 40: 75, in either order of
      *> the addends. With one time for the whole clause a sum is 55
      *> (D1 alone) or 77 (every GENERATE).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMTIMES.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "sumtimes.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       WORKING-STORAGE SECTION.
       01  A PIC 99.
       01  B PIC 99.
       01  W-E PIC ZZ9.
       REPORT SECTION.
       RD  R CONTROL IS FINAL.
       01  D1 TYPE DETAIL LINE PLUS 1.
           05  DA COLUMN 1 PIC 99 SOURCE A.
       01  D2 TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(2) VALUE "D2".
       01  FT TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05  T1 COLUMN 1 PIC 9(3) SUM DA B.
           05  T2 COLUMN 5 PIC 9(3) SUM B DA.
       PROCEDURE DIVISION.
       DECLARATIVES.
       FT-USE SECTION.
           USE BEFORE REPORTING FT.
       FT-P.
           MOVE T1 TO W-E
           DISPLAY "DETAIL ITEM FIRST " W-E
           MOVE T2 TO W-E
           DISPLAY "DETAIL ITEM LAST " W-E.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R
           MOVE 1 TO A
           MOVE 10 TO B
           GENERATE D1
           MOVE 2 TO A
           MOVE 20 TO B
           GENERATE D2
           MOVE 4 TO A
           MOVE 40 TO B
           GENERATE D1
           TERMINATE R
           CLOSE PRT
           STOP RUN.
