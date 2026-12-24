*>--- conformance-case
*> id: operand_order_operands_before_operators
*> rules: [GR-14.6.4-p2, 2014-GR-14.6.4-p2, 2002-GR-14.5.4-p2]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> ISO 14.6.4: "the identifiers within a statement are evaluated in left
*> to right order as the first operation of the execution of that
*> statement". T has 3 elements and I is 4, so T(I) sets
*> EC-BOUND-SUBSCRIPT (8.4.2.3.4 GR2); Z is zero, so 1 / Z sets
*> EC-SIZE-ZERO-DIVIDE (14.7.5).
*> The operands of what is evaluated together are identified before an
*> operator of it is performed, so the condition that exists is the
*> subscript's, whatever the order written. A compiler that evaluates the
*> expression from left to right, operands and operators as they come,
*> sets the size error in 1, 3 to 8, 12, 13, 16 to 20, 24, 25, 27, 29 and
*> 30.
*> 1 to 10: the initial evaluation of an arithmetic statement. "All item
*> identification for the data items involved in the initial evaluation is
*> done at the start of the execution of the statement" (14.7.7 rule 4a),
*> and the SIZE ERROR phrase is not for a condition raised "during item
*> identification" (14.7.5).
*> 11: a receiving item is identified "as each data item is accessed"
*> (14.7.7 rule 4b), and the initial evaluation has failed before.
*> 12 to 17: a condition. One that is not evaluated, because the condition
*> before it decides, raises nothing (8.8.4.13): 14; and the condition
*> before it is evaluated whole: 15.
*> 18 to 23: EVALUATE gives each selection subject its value "at the
*> beginning of the execution" (14.9.13.4 GR3) and compares it with an
*> object when the pair is reached (GR4); a range is two comparisons.
*> 24 to 27: "If a step in the evaluation of an identifier requires
*> evaluation of another identifier or an arithmetic expression, that
*> evaluation is done in full before proceeding to the next step"
*> (14.6.4). The two expressions of a reference modifier are two
*> evaluations, in order.
*> 28: the arguments of a function "are evaluated individually in the
*> order specified in the list of arguments" (8.4.3.2.4 GR2).
*> 29 and 30: any other statement.
>>TURN EC-BOUND EC-SIZE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. OPORD1.
PROCEDURE DIVISION.
P1.
    CALL "OPORD1M"
    STOP RUN.
END PROGRAM OPORD1.
IDENTIFICATION DIVISION.
PROGRAM-ID. OPORD1C.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC S9(9) COMP.
01 B PIC S9(9) COMP.
PROCEDURE DIVISION USING A B.
P1.
    DISPLAY "  OPORD1C ran"
    GOBACK.
END PROGRAM OPORD1C.
IDENTIFICATION DIVISION.
PROGRAM-ID. OPORD1M.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    PROGRAM OPORD1C
    FUNCTION ALL INTRINSIC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 TB.
   05 T PIC 9 OCCURS 3 INDEXED BY X VALUE 2.
01 TC.
   05 C PIC X(2) OCCURS 3 VALUE "ab".
01 I PIC 99 VALUE 4.
01 Z PIC 9 VALUE 0.
01 ONE PIC 9 VALUE 1.
01 R PIC S9(4) VALUE 0.
01 Q PIC S9(4) VALUE 0.
01 W PIC X(8) VALUE "12345678".
PROCEDURE DIVISION.
DECLARATIVES.
D1 SECTION.
    USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
D1P.
    DISPLAY "  SUBSCRIPT"
    RESUME AT NEXT STATEMENT.
D2 SECTION.
    USE AFTER EXCEPTION CONDITION EC-SIZE.
D2P.
    DISPLAY "  SIZE"
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
M1.
    DISPLAY "01 COMPUTE quotient + item"
    COMPUTE R = 1 / Z + T(I)
    DISPLAY "02 COMPUTE item + quotient"
    COMPUTE R = T(I) + 1 / Z
    DISPLAY "03 COMPUTE SIZE ERROR"
    COMPUTE R = 1 / Z + T(I)
        ON SIZE ERROR DISPLAY "  PHRASE"
    END-COMPUTE
    DISPLAY "04 COMPUTE quotient * item"
    COMPUTE R = (1 / Z) * T(I)
    DISPLAY "05 COMPUTE quotient ** item"
    COMPUTE R = (1 / Z) ** T(I)
    DISPLAY "06 COMPUTE item in a divisor"
    COMPUTE R = 1 / Z / T(I)
    DISPLAY "07 COMPUTE two receivers"
    COMPUTE R Q = 1 / Z - T(I)
    DISPLAY "08 COMPUTE two items"
    COMPUTE R = T(1) / Z + T(2) + T(I)
    DISPLAY "09 COMPUTE no item out of range"
    COMPUTE R = T(1) / Z + T(2)
    DISPLAY "10 COMPUTE SIZE ERROR, no item out of range"
    COMPUTE R = T(1) / Z + T(2)
        ON SIZE ERROR DISPLAY "  PHRASE"
    END-COMPUTE
    DISPLAY "11 COMPUTE receiving item"
    COMPUTE T(I) = 1 / Z
    DISPLAY "12 IF quotient > item"
    IF 1 / Z > T(I) DISPLAY "  TRUE" ELSE DISPLAY "  FALSE" END-IF
    DISPLAY "13 IF quotient + item POSITIVE"
    IF 1 / Z + T(I) IS POSITIVE DISPLAY "  TRUE" ELSE DISPLAY "  FALSE" END-IF
    DISPLAY "14 IF not reached"
    IF I <= 3 AND 1 / Z > T(I) DISPLAY "  TRUE" ELSE DISPLAY "  FALSE" END-IF
    DISPLAY "15 IF two conditions"
    IF 1 / Z > 1 AND T(I) = 2 DISPLAY "  TRUE" ELSE DISPLAY "  FALSE" END-IF
    DISPLAY "16 PERFORM UNTIL"
    PERFORM UNTIL 1 / Z > T(I)
        DISPLAY "  BODY"
        EXIT PERFORM
    END-PERFORM
    DISPLAY "17 SEARCH WHEN"
    SET X TO 1
    SEARCH T
        AT END DISPLAY "  AT END"
        WHEN 1 / Z > T(I) DISPLAY "  FOUND"
    END-SEARCH
    DISPLAY "18 EVALUATE two subjects, quotient first"
    EVALUATE 1 / Z ALSO T(I)
        WHEN 1 ALSO 2 DISPLAY "  WHEN"
    END-EVALUATE
    DISPLAY "19 EVALUATE two subjects, two phrases"
    EVALUATE 1 / Z ALSO T(I) + 1
        WHEN 1 ALSO 2 DISPLAY "  WHEN"
        WHEN 2 ALSO 3 DISPLAY "  WHEN"
    END-EVALUATE
    DISPLAY "20 EVALUATE one subject"
    EVALUATE 1 / Z + T(I)
        WHEN 1 DISPLAY "  WHEN"
    END-EVALUATE
    DISPLAY "21 EVALUATE subject before object"
    EVALUATE 1 / Z
        WHEN T(I) DISPLAY "  WHEN"
    END-EVALUATE
    DISPLAY "22 EVALUATE range"
    EVALUATE ONE
        WHEN 1 / Z THRU T(I) DISPLAY "  WHEN"
    END-EVALUATE
    DISPLAY "23 EVALUATE object not reached"
    EVALUATE ONE
        WHEN 1 DISPLAY "  WHEN"
        WHEN 1 / Z + T(I) DISPLAY "  WHEN 2"
    END-EVALUATE
    DISPLAY "24 subscript expression"
    MOVE C(1 / Z + T(I)) TO W(1:2)
    DISPLAY "25 subscript expression in an operand"
    COMPUTE R = 1 / Z + T(T(I) + 1)
    DISPLAY "26 reference modifier, two expressions"
    MOVE W(1 / Z : T(I)) TO W(1:2)
    DISPLAY "27 reference modifier, one expression"
    MOVE W(1 / Z + T(I) : 1) TO W(1:2)
    DISPLAY "28 function arguments"
    COMPUTE R = MAX(1 / Z T(I)) + 1
    DISPLAY "29 SET index"
    SET X TO 1 / Z + T(I)
    DISPLAY "30 CALL"
    CALL OPORD1C USING BY CONTENT 1 / Z BY CONTENT T(I) + 1
    GOBACK.
END PROGRAM OPORD1M.
