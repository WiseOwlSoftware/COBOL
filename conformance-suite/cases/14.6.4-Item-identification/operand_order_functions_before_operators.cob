*>--- conformance-case
*> id: operand_order_functions_before_operators
*> rules: [GR-14.6.4-p2, 2014-GR-14.6.4-p2, 2002-GR-14.5.4-p2,
*>    GR-15.3-p5, 2014-GR-15.3-p5, 2002-GR-15.2-p3]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> ISO 14.6.4: function evaluation is a step of item identification, and
*> "the identifiers within a statement are evaluated in left to right
*> order as the first operation of the execution of that statement". SQRT
*> of a negative argument sets EC-ARGUMENT-FUNCTION (15.84.3), T(I) is
*> beyond the table (EC-BOUND-SUBSCRIPT) and 1 / Z sets
*> EC-SIZE-ZERO-DIVIDE. The functions and the items of what is evaluated
*> together are evaluated from left to right, and an operator after all of
*> them.
*> The arithmetic of an argument belongs to the evaluation of that
*> argument (8.4.3.2.4 GR2), in its place among the operands: 9 and 10. A
*> user-defined function runs in its place too: 11 to 13.
>>TURN EC-BOUND EC-SIZE EC-ARGUMENT CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. OPORD2.
PROCEDURE DIVISION.
P1.
    CALL "OPORD2M"
    STOP RUN.
END PROGRAM OPORD2.
IDENTIFICATION DIVISION.
FUNCTION-ID. OPORD2F.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC 9.
01 R PIC 9.
PROCEDURE DIVISION USING A RETURNING R.
P1.
    DISPLAY "  OPORD2F ran"
    MOVE A TO R
    GOBACK.
END FUNCTION OPORD2F.
IDENTIFICATION DIVISION.
PROGRAM-ID. OPORD2M.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION OPORD2F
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
D3 SECTION.
    USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
D3P.
    DISPLAY "  ARGUMENT"
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
M1.
    DISPLAY "01 quotient + function"
    COMPUTE R = 1 / Z + SQRT(0 - 1)
    DISPLAY "02 function + quotient"
    COMPUTE R = SQRT(0 - 1) + 1 / Z
    DISPLAY "03 quotient + function of the item"
    COMPUTE R = 1 / Z + ABS(T(I))
    DISPLAY "04 quotient + function + item"
    COMPUTE R = 1 / Z + SQRT(0 - 1) + T(I)
    DISPLAY "05 quotient + item + function"
    COMPUTE R = 1 / Z + T(I) + SQRT(0 - 1)
    DISPLAY "06 SIZE ERROR phrase, function"
    COMPUTE R = 1 / Z + SQRT(0 - 1)
        ON SIZE ERROR DISPLAY "  PHRASE"
    END-COMPUTE
    DISPLAY "07 SIZE ERROR phrase, item + function"
    COMPUTE R = 1 / Z + T(I) + SQRT(0 - 1)
        ON SIZE ERROR DISPLAY "  PHRASE"
    END-COMPUTE
    DISPLAY "08 SIZE ERROR phrase, function + item"
    COMPUTE R = 1 / Z + SQRT(0 - 1) + T(I)
        ON SIZE ERROR DISPLAY "  PHRASE"
    END-COMPUTE
    DISPLAY "09 quotient in an argument + item"
    COMPUTE R = ABS(1 / Z) + T(I)
    DISPLAY "10 item + quotient in an argument"
    COMPUTE R = T(I) + ABS(1 / Z)
    DISPLAY "11 quotient + user function"
    COMPUTE R = 1 / Z + OPORD2F(ONE)
    DISPLAY "12 quotient + user function + item"
    COMPUTE R = 1 / Z + OPORD2F(ONE) + T(I)
    DISPLAY "13 function + user function"
    COMPUTE R = SQRT(0 - 1) + OPORD2F(ONE)
    DISPLAY "14 IF quotient > function"
    IF 1 / Z > SQRT(0 - 1) DISPLAY "  TRUE" ELSE DISPLAY "  FALSE" END-IF
    DISPLAY "15 IF function not reached"
    IF I <= 3 AND 1 / Z > SQRT(0 - 1) DISPLAY "  TRUE" ELSE DISPLAY "  FALSE" END-IF
    DISPLAY "16 EVALUATE subjects, function first"
    EVALUATE SQRT(0 - 1) ALSO T(I)
        WHEN 1 ALSO 2 DISPLAY "  WHEN"
    END-EVALUATE
    DISPLAY "17 EVALUATE subjects, item first"
    EVALUATE T(I) ALSO SQRT(0 - 1)
        WHEN 1 ALSO 2 DISPLAY "  WHEN"
    END-EVALUATE
    DISPLAY "18 EVALUATE subjects, quotient first"
    EVALUATE 1 / Z ALSO SQRT(0 - 1)
        WHEN 1 ALSO 2 DISPLAY "  WHEN"
    END-EVALUATE
    GOBACK.
END PROGRAM OPORD2M.
