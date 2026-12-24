*>--- conformance-case
*> id: pb9207_function_pointer_result_content
*> rules: [GR-8.4.3.2.4-1, GR-14.6.5-p1, GR-14.6.5-p2, 2014-GR-14.6.5-p1, 2014-GR-14.6.5-p2]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The function is activated through a function-pointer, so the activating element knows the description of its
*> returning item from the prototype function only. What the function returns is the content of its own returning
*> item (§2023:14.6.5, §2014:14.6.5), whatever that content is:
*>   1  the characters +1X3, which are not numeric (the class condition, §2023:8.8.4.4.4 GR3 n);
*>   2  a negative zero, whose sign a MOVE to a signed item represents (§2023:14.9.25.4 GR6d.2.a,
*>      §2014:14.9.24.3 GR6d.2.a);
*>   3  the number 12.
*> The class condition decides 1 before any numeric use of it, so no statement has incompatible data
*> (kb/Work PB9207).
*>
*> EXPECTED VALUES: 1 NOT NUMERIC, OTHER; 2 NUMERIC, -000; 3 NUMERIC, +012; the sum 12 * 2 + 12 is +036.
IDENTIFICATION DIVISION.
FUNCTION-ID. PB9207F.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 NZ PIC S9(3) SIGN LEADING SEPARATE.
01 NZ-X REDEFINES NZ PIC X(4).
LINKAGE SECTION.
01 A PIC 9.
01 R PIC S9(3) SIGN LEADING SEPARATE.
01 R-X REDEFINES R PIC X(4).
PROCEDURE DIVISION USING A RETURNING R.
    MOVE "-000" TO NZ-X.
    EVALUATE A
      WHEN 1 MOVE "+1X3" TO R-X
      WHEN 2 MOVE NZ TO R
      WHEN OTHER MOVE 12 TO R
    END-EVALUATE.
    GOBACK.
END FUNCTION PB9207F.
IDENTIFICATION DIVISION.
FUNCTION-ID. PB9207P.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC 9.
01 R PIC S9(3) SIGN LEADING SEPARATE.
PROCEDURE DIVISION USING A RETURNING R.
    MOVE 7 TO R.
    GOBACK.
END FUNCTION PB9207P.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9207M.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION PB9207F FUNCTION PB9207P.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 FP USAGE FUNCTION-POINTER TO PB9207P.
01 K PIC 9.
01 W PIC S9(3) SIGN LEADING SEPARATE.
01 W-X REDEFINES W PIC X(4).
PROCEDURE DIVISION.
P1.
    SET FP TO ADDRESS OF FUNCTION PB9207F.
    PERFORM VARYING K FROM 1 BY 1 UNTIL K > 3
      IF FP(K) IS NUMERIC
        DISPLAY "NUMERIC"
        MOVE FP(K) TO W
        DISPLAY W-X
      ELSE
        DISPLAY "NOT NUMERIC"
        EVALUATE FP(K)
          WHEN NUMERIC DISPLAY "NUMERIC"
          WHEN OTHER DISPLAY "OTHER"
        END-EVALUATE
      END-IF
    END-PERFORM.
    MOVE 3 TO K.
    COMPUTE W = FP(K) * 2 + FP(K).
    DISPLAY W-X.
    STOP RUN.
END PROGRAM PB9207M.
