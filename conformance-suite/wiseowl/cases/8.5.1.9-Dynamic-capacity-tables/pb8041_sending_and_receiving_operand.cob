*>--- conformance-case
*> id: pb8041_sending_and_receiving_operand
*> rules: [GR-8.5.1.9.2-p2, 2014-GR-8.5.1.6.3.1-p2, GR-8.5.1.9.3-p1, 2014-GR-8.5.1.6.3.2-p1]
*> accept: {from: 2014}
*> source-format: free
*>---
      *> kb/Work PB8041; determination D-DYNREF. An operand whose value the statement uses and replaces is a sending and a
      *> receiving operand (14.6.7). As a sending operand its subscript is outside the table's current capacity: a reference
      *> "as a sending operand behaves" as one to a fixed table of that capacity (8.5.1.9.2; 2014:8.5.1.6.3.1), so
      *> EC-BOUND-SUBSCRIPT exists before the statement has a value to store, and no element is created.
      *>  1 to 10  STRING and UNSTRING POINTER, TALLYING, INSPECT, ADD TO, SET UP BY, SEARCH VARYING and FREE.
      *>  11       reference modification of a receiving operand: a receiving reference alone, so the element is created.
      *>  12 to 17 the arithmetic statements and MOVE, and an element read past the capacity by a statement that would create
      *>           a later one.
>>TURN EC-BOUND-SUBSCRIPT CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8041RW.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T. 02 E PIC X(3) OCCURS DYNAMIC CAPACITY IN C TO 2.
01 U. 02 N PIC 9(3) OCCURS DYNAMIC CAPACITY IN UC TO 2.
01 PTT TYPEDEF STRONG. 02 PP POINTER OCCURS DYNAMIC CAPACITY IN PC TO 2.
01 PT TYPE PTT.
01 L PIC 99.
01 WS PIC X(9) VALUE "ab,cd,ef".
01 IT. 02 IE PIC 9 OCCURS 3 INDEXED BY IX.
PROCEDURE DIVISION.
DECLARATIVES.
D2 SECTION. USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
DQ. DISPLAY "SUBSCRIPT " WITH NO ADVANCING. RESUME AT NEXT STATEMENT.
END DECLARATIVES.
M SECTION.
MP.
 STRING "x" DELIMITED BY SIZE INTO WS WITH POINTER N (3) MOVE UC TO L DISPLAY "1 " L
 SET UC TO 0 UNSTRING WS DELIMITED BY "," INTO E (1) TALLYING IN N (3) MOVE UC TO L DISPLAY "2 " L
 SET UC TO 0 UNSTRING WS DELIMITED BY "," INTO E (1) WITH POINTER N (3) MOVE UC TO L DISPLAY "3 " L
 SET UC TO 0 INSPECT WS TALLYING N (3) FOR ALL "a" MOVE UC TO L DISPLAY "4 " L
 SET C TO 0 INSPECT E (3) REPLACING ALL "a" BY "b" MOVE C TO L DISPLAY "5 " L
 SET C TO 0 INSPECT E (3) CONVERTING "a" TO "b" MOVE C TO L DISPLAY "6 " L
 SET UC TO 0 ADD 1 TO N (3) MOVE UC TO L DISPLAY "7 " L
 SET PC TO 0 SET PP (3) UP BY 1 MOVE PC TO L DISPLAY "8 " L
 SET UC TO 0 SET IX TO 1 SEARCH IE VARYING N (3) AT END CONTINUE WHEN IE (IX) = 9 CONTINUE END-SEARCH MOVE UC TO L DISPLAY "9 " L
 SET PC TO 0 FREE PP (3) MOVE PC TO L DISPLAY "10 " L
 SET C TO 0 MOVE "z" TO E (3) (2:1) MOVE C TO L DISPLAY "11 " L "[" E (3) (2:1) "]"
 SET UC TO 0 COMPUTE N (3) = N (3) + 1 MOVE UC TO L DISPLAY "12 " L
 SET UC TO 0 SUBTRACT 1 FROM N (3) MOVE UC TO L DISPLAY "13 " L
 SET UC TO 0 MULTIPLY 2 BY N (3) MOVE UC TO L DISPLAY "14 " L
 SET UC TO 0 DIVIDE 2 INTO N (3) MOVE UC TO L DISPLAY "15 " L
 SET UC TO 0 MOVE N (3) TO N (3) MOVE UC TO L DISPLAY "16 " L
 SET UC TO 0 ADD N (2) 1 GIVING N (3) MOVE UC TO L DISPLAY "17 " L
 STOP RUN.
END PROGRAM PB8041RW.
