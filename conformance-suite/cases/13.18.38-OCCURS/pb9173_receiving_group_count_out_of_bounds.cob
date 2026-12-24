*>--- conformance-case
*> id: pb9173_receiving_group_count_out_of_bounds
*> rules: [GR-13.18.38.4-7, 2014-GR-13.18.38.3-7, 2002-GR-13.16.36.3-7]
*> accept: {from: 2002}
*> requires: [A.4.12]
*> source-format: free
*> portable: unverified
*>---
*> §2023:13.18.38.4 GR7 (§2014:13.18.38.3 GR7, §2002:13.16.36.3 GR7): "At the time the subject of entry is referenced or any data item subordinate or
*> superordinate to the subject of entry is referenced, the value of the data item referenced by data-name-1 shall fall within the bounds from integer-1
*> through integer-2. If the value of the data item does not fall within the specified bounds, the EC-BOUND-ODO exception condition is set to exist."
*> G holds the table and data-name-1, and is superordinate to the subject. A receiving reference is a reference: GR8 b) takes the maximum length for it and
*> says nothing of the bounds. So each statement that receives into G with the count 0 or 6 sets the condition, READ INTO by the MOVE it implies,
*> and a function's result does when it is referenced, its count in the group or a formal parameter. With the count in bounds, and with checking off, no
*> statement sets it, and the MOVE gives the count.
>>TURN EC-BOUND-ODO CHECKING ON
IDENTIFICATION DIVISION.
FUNCTION-ID. PB9173I.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC 9.
01 R.
   02 N PIC 9.
   02 E PIC X OCCURS 1 TO 5 DEPENDING ON N.
PROCEDURE DIVISION USING A RETURNING R.
    MOVE A TO N.
END FUNCTION PB9173I.
IDENTIFICATION DIVISION.
FUNCTION-ID. PB9173O.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC 9.
01 R.
   02 Z PIC X.
   02 E PIC X OCCURS 1 TO 5 DEPENDING ON A.
PROCEDURE DIVISION USING A RETURNING R.
    MOVE "Z" TO Z.
END FUNCTION PB9173O.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9173.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION PB9173I FUNCTION PB9173O.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "PB9173F".
DATA DIVISION.
FILE SECTION.
FD F.
01 FR PIC X(6).
WORKING-STORAGE SECTION.
01 S PIC X(6) VALUE "3ABCDE".
01 T PIC X(6).
01 G.
   02 N PIC 9.
   02 E PIC X OCCURS 1 TO 5 DEPENDING ON N.
PROCEDURE DIVISION.
DECLARATIVES.
D1 SECTION.
    USE AFTER EXCEPTION CONDITION EC-BOUND-ODO.
D1P.
    DISPLAY "  " FUNCTION EXCEPTION-STATUS
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
P1.
    OPEN OUTPUT F
    WRITE FR FROM S
    WRITE FR FROM S
    CLOSE F
    OPEN INPUT F
    DISPLAY "MOVE"
    MOVE 0 TO N
    MOVE S TO G
    MOVE 6 TO N
    MOVE S TO G
    DISPLAY "MOVE REFERENCE-MODIFIED"
    MOVE 0 TO N
    MOVE S TO G(2:3)
    DISPLAY "INITIALIZE"
    MOVE 0 TO N
    INITIALIZE G
    DISPLAY "STRING"
    MOVE 0 TO N
    STRING "1" DELIMITED BY SIZE INTO G
    DISPLAY "UNSTRING"
    MOVE 0 TO N
    UNSTRING S DELIMITED BY "X" INTO G
    DISPLAY "READ INTO"
    MOVE 0 TO N
    READ F INTO G
    DISPLAY "RESULT"
    DISPLAY "[" PB9173I(6) "]"
    DISPLAY "[" PB9173O(6) "]"
    MOVE PB9173O(0) TO T
    DISPLAY "IN BOUNDS"
    MOVE 1 TO N
    MOVE S TO G
    DISPLAY "[" G "]"
    INITIALIZE G
    MOVE 5 TO N
    READ F INTO G
    DISPLAY "[" G "]"
    CLOSE F.
>>TURN EC-BOUND-ODO CHECKING OFF
P2.
    DISPLAY "CHECKING OFF"
    MOVE 0 TO N
    MOVE S TO G
    DISPLAY "[" G "]"
    STOP RUN.
END PROGRAM PB9173.
