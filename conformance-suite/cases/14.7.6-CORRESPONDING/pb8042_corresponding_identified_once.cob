*>--- conformance-case
*> id: pb8042_corresponding_identified_once
*> rules: [GR-14.7.6-p3, 2002-GR-14.6.5-p3]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
      *> "Any item identification associated with a corresponding pair of operands is done at the start of the execution of the
      *> statement containing the CORRESPONDING phrase, not at the start of the implied statement used for the pair of operands"
      *> (2023:14.7.6; 2014:14.7.5; 2002:14.6.5), so a subscript that is an item of the receiving group and is changed by the first pair
      *> does not move the second.
      *>  1  a table element.    2  a group that redefines an item of the element.    3  an element of a redefining table.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8042IO.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 S. 02 K PIC 9 VALUE 2. 02 A PIC 9 VALUE 9.
01 F. 02 FT OCCURS 3. 03 K PIC 9 VALUE 1. 03 A PIC 9 VALUE 1. 03 B PIC XX VALUE "12". 03 BR REDEFINES B. 04 K2 PIC 9. 04 A2 PIC 9.
01 S2. 02 K2 PIC 9 VALUE 3. 02 A2 PIC 9 VALUE 7.
01 RT PIC X(6) VALUE "112233".
01 RV REDEFINES RT. 02 VT OCCURS 3. 03 K PIC 9. 03 A PIC 9.
PROCEDURE DIVISION.
 MOVE CORRESPONDING S TO FT (K OF FT (1)) DISPLAY "1 " F
 MOVE CORRESPONDING S2 TO BR (K2 OF BR (1)) DISPLAY "2 " F
 MOVE CORRESPONDING S TO VT (K OF VT (1)) DISPLAY "3 " RT
 STOP RUN.
END PROGRAM PB8042IO.
