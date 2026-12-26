      *>--- conformance-case
      *> id: strong14_tables_moved_between_the_kinds
      *> rules: [GR-14.6.9.2-p1, GR-14.6.9.2-p4, GR-14.6.9.2-2,
      *>    2014-GR-8.5.1.6.3.5.1-2, GR-14.6.9.2-p3,
      *>    2014-GR-8.5.1.6.3.5.1-p4]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:14.6.9.2: "A dynamic-capacity table may be moved as part
      *> of a variable-length group to or from another table, whether
      *> dynamic-capacity, occurs-depending, or fixed-capacity, defined
      *> in a compatible group ... The operation recreates or
      *> overwrites the receiving table with a copy of the sending
      *> table"; "Correspondingly numbered elements are moved according
      *> to the rules of the MOVE statement". GR's table has 4 elements
      *> before each MOVE. It has the capacity of the sender after it,
      *> 2 or 3: a compiler that only overwrites elements keeps 4. TV's
      *> elements have another decimal point than TN's: 012 becomes
      *> 12.0, where a move of the characters gives 01.2.
      *> The last group is about a receiving table that is not a
      *> dynamic-capacity one: "If the sending table has a lower current
      *> capacity than the receiving table, all the remaining elements
      *> of the receiving table are space filled". The occurs-depending
      *> table has 4 elements then, the sending table 2. A compiler that
      *> fills fixed tables only leaves old, one that fills the first
      *> remaining element only leaves the last old.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14TBK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 2.
       01 GO-1.
          05 HO PIC X(2) VALUE "oo".
          05 TOD PIC X(3) OCCURS 1 TO 4 TIMES DEPENDING ON K.
       01 GD.
          05 HD PIC X(2) VALUE "dd".
          05 TD PIC X(3) OCCURS DYNAMIC CAPACITY IN CD FROM 1 TO 6.
       01 GF.
          05 HF PIC X(2) VALUE "ff".
          05 TF PIC X(3) OCCURS 3 TIMES.
       01 GR.
          05 HR PIC X(2).
          05 TR PIC X(3) OCCURS DYNAMIC CAPACITY IN CR FROM 1 TO 6.
       01 GN.
          05 HN PIC X(2) VALUE "nn".
          05 TN PIC 9(3) OCCURS DYNAMIC CAPACITY IN CN FROM 1 TO 6.
       01 GV.
          05 HV PIC X(2).
          05 TV PIC 9(2)V9 OCCURS DYNAMIC CAPACITY IN CV FROM 1 TO 6.
       01 C-ED PIC Z9.
       01 V-ED PIC Z9.9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "o-1" TO TOD (1)
           MOVE "o-2" TO TOD (2)
           MOVE "old" TO TR (4)
           MOVE GO-1 TO GR
           PERFORM SHOW-P
           MOVE "d-1" TO TD (1)
           MOVE "d-2" TO TD (2)
           MOVE "old" TO TR (4)
           MOVE GD TO GR
           PERFORM SHOW-P
           MOVE "f-1" TO TF (1)
           MOVE "f-2" TO TF (2)
           MOVE "f-3" TO TF (3)
           MOVE "old" TO TR (4)
           MOVE GF TO GR
           PERFORM SHOW-P
           DISPLAY "THIRD " TR (3)
           MOVE GR TO GO-1
           DISPLAY HO " " TOD (1) " " TOD (2)
           MOVE 12 TO TN (1)
           MOVE 345 TO TN (2)
           MOVE GN TO GV
           MOVE TV (1) TO V-ED
           DISPLAY HV " " V-ED
           MOVE TV (2) TO V-ED
           DISPLAY HV " " V-ED
           MOVE 4 TO K
           MOVE "old" TO TOD (1) TOD (2) TOD (3) TOD (4)
           MOVE GD TO GO-1
           DISPLAY "[" TOD (1) "][" TOD (2) "][" TOD (3) "]["
               TOD (4) "]"
           STOP RUN.
       SHOW-P.
           MOVE CR TO C-ED
           DISPLAY HR C-ED " " TR (1) " " TR (2).
