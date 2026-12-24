*>--- conformance-case
*> id: pb9170_function_result_current_length
*> rules: [GR-14.6.5-p2, 2014-GR-14.6.5-p2, 2002-GR-14.5.5-p2]
*> accept: {from: 2002}
*> requires: [A.3-15]
*> source-format: free
*> portable: unverified
*>---
*> The temporary data item of a function-identifier has the description of the function's RETURNING item (§2023:8.4.3.2.4 GR1,
*> §2014:8.4.2.2.3 GR1, §2002:8.4.2.2.3 GR1). When that is a group with an OCCURS DEPENDING ON table, a sending reference to it uses "only that part of the
*> table area that is specified by the value of the data item referenced by data-name-1 at the start of the operation"
*> (§2023:13.18.38.4 GR8b and GR8a, §2014:13.18.38.3 GR8, §2002:13.16.36.3 GR8), as a reference to a data item of that description does, and FUNCTION
*> LENGTH counts that part.
*> PB9170I holds its count in the group. PB9170O counts by its formal parameter and PB9170W by its working storage, items that are not in the
*> result: the count is the one the function ended with. PB9170I and PB9170W fill all five occurrences, so the use of the maximum length shows more
*> characters K, and a count taken from another activation shows another length.
*> The last line has FUNCTION LENGTH of a group before an activation in one expression: 3 for G (count 2), then 5 for the result.
IDENTIFICATION DIVISION.
FUNCTION-ID. PB9170I.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC 9.
01 R.
   02 N PIC 9.
   02 E PIC X OCCURS 1 TO 5 DEPENDING ON N.
PROCEDURE DIVISION USING A RETURNING R.
    MOVE 5 TO N
    MOVE "K" TO E(1) E(2) E(3) E(4) E(5)
    MOVE A TO N.
END FUNCTION PB9170I.
IDENTIFICATION DIVISION.
FUNCTION-ID. PB9170O.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 I PIC 9.
LINKAGE SECTION.
01 A PIC 9.
01 R.
   02 Z PIC X.
   02 E PIC X OCCURS 1 TO 5 DEPENDING ON A.
PROCEDURE DIVISION USING A RETURNING R.
    MOVE "Z" TO Z
    PERFORM VARYING I FROM 1 BY 1 UNTIL I > A
        MOVE "K" TO E(I)
    END-PERFORM.
END FUNCTION PB9170O.
IDENTIFICATION DIVISION.
FUNCTION-ID. PB9170W.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC 9(4) BINARY.
LINKAGE SECTION.
01 A PIC 9.
01 R.
   02 Z PIC X.
   02 E PIC X OCCURS 1 TO 5 DEPENDING ON W.
PROCEDURE DIVISION USING A RETURNING R.
    MOVE 5 TO W
    MOVE "W" TO Z
    MOVE "K" TO E(1) E(2) E(3) E(4) E(5)
    MOVE A TO W.
END FUNCTION PB9170W.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9170.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION PB9170I FUNCTION PB9170O FUNCTION PB9170W.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T PIC X(8).
01 L PIC 99.
01 G.
   02 GN PIC 9 VALUE 2.
   02 GE PIC X OCCURS 1 TO 5 DEPENDING ON GN VALUE "G".
PROCEDURE DIVISION.
    DISPLAY "[" PB9170I(3) "][" PB9170O(3) "][" PB9170W(3) "]"
    DISPLAY "[" PB9170I(1) "][" PB9170O(4) "][" PB9170W(2) "]"
    MOVE PB9170I(3) TO T
    DISPLAY "[" T "]"
    MOVE PB9170O(3) TO T
    DISPLAY "[" T "]"
    MOVE SPACES TO T
    STRING PB9170O(1) PB9170I(2) "!" DELIMITED BY SIZE INTO T
    DISPLAY "[" T "]"
    IF PB9170I(3) = "3KKK" DISPLAY "EQUAL" ELSE DISPLAY "NOT EQUAL" END-IF
    IF PB9170O(1) = PB9170O(2) DISPLAY "EQUAL" ELSE DISPLAY "NOT EQUAL" END-IF
    DISPLAY "[" FUNCTION REVERSE(PB9170I(2)) "]"
    CALL "PB9170S" AS NESTED USING BY CONTENT PB9170I(3)
    CALL "PB9170S" AS NESTED USING BY CONTENT PB9170W(1)
    MOVE FUNCTION LENGTH(PB9170I(3)) TO L
    DISPLAY L
    MOVE FUNCTION LENGTH(PB9170O(1)) TO L
    DISPLAY L
    MOVE FUNCTION LENGTH(PB9170W(5)) TO L
    DISPLAY L
    COMPUTE L = FUNCTION LENGTH(G) * 10 + FUNCTION LENGTH(PB9170O(4))
    DISPLAY L
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9170S.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC X(8).
PROCEDURE DIVISION USING P.
    DISPLAY "[" P "]".
END PROGRAM PB9170S.
END PROGRAM PB9170.
