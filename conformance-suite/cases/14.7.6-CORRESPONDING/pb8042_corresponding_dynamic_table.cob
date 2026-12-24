*>--- conformance-case
*> id: pb8042_corresponding_dynamic_table
*> rules: [GR-14.7.6-p1, GR-14.7.6-p3, GR-14.9.25.4-11, GR-14.9.2.4-5, GR-14.9.44.4-5, 2014-GR-14.7.5-p1, 2014-GR-14.9.2.3-5, GR-8.5.1.9.3-p1, 2014-GR-8.5.1.6.3.2-p1, GR-8.5.1.9.2-p2, 2014-GR-8.5.1.6.3.1-p2]
*> accept: {from: 2014}
*> requires: [A.4.4, A.4.12]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB8042. A group that is an element of a dynamic-capacity table is an operand of CORRESPONDING as any group is
      *> (14.7.6; 2014:14.7.5). It is identified once; as the receiving group of a MOVE an element past the capacity is created
      *> (8.5.1.9.3; 2014:8.5.1.6.3.2), and as a sending group, or the group an ADD adds to, it is outside the table (8.5.1.9.2;
      *> 2014:8.5.1.6.3.1).
      *>  1  MOVE to element 3 of a table with expected capacity 2: created, EC-BOUND-OVERFLOW once, K keeps its VALUE.
      *>  2, 3  ADD and SUBTRACT.    4  MOVE from an element.    5, 6  ADD to, and MOVE from, an element that does not exist.
      *>  7  no corresponding pair: nothing is stored, nothing is created.
      *>  8  a dynamic table inside a fixed one.    9, 10  a group that redefines an item of the element.
      *>  11 the subscript is an item the MOVE changes: the group was identified before.
      *>  12 from one element to the next.    13  ADD with SIZE ERROR.    14, 15  INITIALIZE of the same element.
>>TURN EC-BOUND-SUBSCRIPT EC-BOUND-OVERFLOW CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8042DT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 S. 02 A PIC 9 VALUE 4. 02 B PIC X VALUE "s". 02 SG. 03 D PIC 99 VALUE 7. 02 RR PIC X(2) VALUE "Q5".
01 T. 02 GE OCCURS DYNAMIC CAPACITY IN C TO 2 INITIALIZED.
  03 B PIC X VALUE "t". 03 A PIC 9 VALUE 1. 03 SG. 04 D PIC 9(3) VALUE 2. 03 K PIC 9 VALUE 1.
  03 RR PIC X(2) VALUE "R1". 03 RQ REDEFINES RR. 04 RA PIC X. 04 RB PIC 9.
01 O. 02 OG OCCURS 2. 03 IG OCCURS DYNAMIC CAPACITY IN IC. 04 A PIC 9. 04 SG. 05 D PIC 99.
01 W. 02 A PIC 9. 02 SG. 03 D PIC 99.
01 X1. 02 RA PIC X VALUE "Z". 02 RB PIC 9 VALUE 8.
01 KS. 02 K PIC 9 VALUE 2. 02 A PIC 9 VALUE 9. 02 B PIC X VALUE "k".
01 NP. 02 NOPE PIC 9 VALUE 9.
01 L PIC 99.
01 I PIC 9 VALUE 3.
PROCEDURE DIVISION.
DECLARATIVES.
DS SECTION. USE AFTER EXCEPTION CONDITION EC-BOUND-OVERFLOW.
DP. DISPLAY "OVERFLOW". RESUME AT NEXT STATEMENT.
D2 SECTION. USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
DQ. DISPLAY "SUBSCRIPT". RESUME AT NEXT STATEMENT.
END DECLARATIVES.
M SECTION.
MP.
 MOVE CORRESPONDING S TO GE (I) MOVE C TO L
 DISPLAY "1 " L A OF GE (3) B OF GE (3) D OF GE (3) K OF GE (3) RR OF GE (3) A OF GE (2)
 ADD CORRESPONDING S TO GE (3) DISPLAY "2 " A OF GE (3) D OF GE (3)
 SUBTRACT CORRESPONDING SG OF S FROM SG OF GE (3) DISPLAY "3 " D OF GE (3)
 MOVE CORRESPONDING GE (3) TO W DISPLAY "4 " W
 SET C TO 0
 ADD CORRESPONDING S TO GE (2) MOVE C TO L DISPLAY "5 " L
 MOVE CORRESPONDING GE (2) TO W MOVE C TO L DISPLAY "6 " L W
 MOVE CORRESPONDING NP TO GE (2) MOVE C TO L DISPLAY "7 " L
 MOVE CORRESPONDING S TO IG (2 2) MOVE 5 TO A OF IG (2 1) MOVE 6 TO D OF IG (2 1)
 ADD CORRESPONDING IG (2 2) TO IG (2 1) DISPLAY "8 " A OF IG (2 1) D OF IG (2 1)
 MOVE CORRESPONDING X1 TO RQ (2) MOVE C TO L DISPLAY "9 " L RR OF GE (2)
 MOVE CORRESPONDING RQ (2) TO X1 DISPLAY "10 " X1
 SET C TO 1 MOVE CORRESPONDING KS TO GE (K OF GE (1)) MOVE C TO L
 DISPLAY "11 " L K OF GE (1) A OF GE (1) B OF GE (1)
 MOVE CORRESPONDING GE (1) TO GE (2) MOVE C TO L DISPLAY "12 " L A OF GE (2)
 MOVE 9 TO A OF GE (2) MOVE 999 TO D OF GE (2)
 ADD CORRESPONDING S TO GE (2) ON SIZE ERROR DISPLAY "SE" NOT ON SIZE ERROR DISPLAY "NSE" END-ADD
 DISPLAY "13 " A OF GE (2) D OF GE (2)
 INITIALIZE GE (2) REPLACING NUMERIC BY 3 DISPLAY "14 " A OF GE (2) D OF GE (2) RR OF GE (2)
 INITIALIZE GE (2) ALL TO VALUE DISPLAY "15 " A OF GE (2) D OF GE (2) RR OF GE (2)
 STOP RUN.
END PROGRAM PB8042DT.
