      *>--- conformance-case
      *> id: fixed_tables_need_no_correspondence
      *> rules: [GR-8.5.1.12.2-p2, 2014-GR-8.5.1.9.1-p2]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.12.2 (§2014:8.5.1.9.1): "Two tables correspond if
      *> at least one of them is a dynamic-capacity table and they
      *> occupy the same relative byte positions within their groups."
      *> A table with a fixed number of occurrences needs no table
      *> opposite it: of the tables, only "each dynamic-capacity table
      *> in either group" needs a corresponding one (§2023:8.5.1.12.1,
      *> §2014:8.5.1.9). Two tables that are both fixed do not
      *> correspond, so their elements need not match.
      *> Each group here is a variable-length group by its one
      *> dynamic-length item, which stands at the same position in the
      *> group it is moved to. So each MOVE is legal, and "the content
      *> of each character position that is not occupied by a
      *> corresponding table is moved to the corresponding character
      *> position" (§2023:14.9.25.4 GR9a, §2014:14.9.24.3 GR9).
      *> 1 G1 to G2: the table F1, two elements of two characters, is
      *>   opposite the items A2 and B2 of three and one.
      *> 2 G3 to G4: the table F3, two elements of three characters, is
      *>   opposite the table F4, three elements of two.
      *> Fails if a corresponding table is asked for every item with an
      *> OCCURS clause, or if two fixed tables are matched: the MOVE is
      *> refused, or the elements are moved one by one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BFXT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  F1 PIC X(2) OCCURS 2 TIMES.
           05  D1 PIC X DYNAMIC LENGTH.
           05  Z1 PIC X VALUE "z".
       01  G2.
           05  A2 PIC X(3).
           05  B2 PIC X.
           05  D2 PIC X DYNAMIC LENGTH.
           05  Z2 PIC X.
       01  G3.
           05  F3 PIC X(3) OCCURS 2 TIMES.
           05  D3 PIC X DYNAMIC LENGTH.
       01  G4.
           05  F4 PIC X(2) OCCURS 3 TIMES.
           05  D4 PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ab" TO F1 (1)
           MOVE "cd" TO F1 (2)
           MOVE "xyz" TO D1
           MOVE G1 TO G2
           DISPLAY "1 " A2 " " B2 " [" D2 "] " Z2
           MOVE "abc" TO F3 (1)
           MOVE "def" TO F3 (2)
           MOVE "xy" TO D3
           MOVE G3 TO G4
           DISPLAY "2 " F4 (1) " " F4 (2) " " F4 (3) " [" D4 "]"
           STOP RUN.
