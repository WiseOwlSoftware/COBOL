*>--- conformance-case
*> id: pb8316_one_argument_value_one_result
*> rules: [RV-15.34.4-1, RV-15.35.4-1, RV-15.82.4-1, RV-15.20.4-1, RV-15.89.4-1, RV-15.8.4-1, RV-15.10.4-1, RV-15.59.4-1]
*> accept: {from: 2002}
*> requires: [A.3-22]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8316 - the returned value is a function of argument-1's VALUE:
*>   §2023:15.34.1, "The EXP function returns an approximation of the
*>   value of e raised to the power of the argument", and so for EXP10, SIN,
*>   COS, TAN, ACOS and ASIN. Each argument here is a multiple of a power of 1/2 that a
*>   FLOAT-LONG item holds exactly, and is given four ways: in the FLOAT-LONG
*>   item F, in the fixed-point item P, as a literal, and as the value MAX
*>   selects from F and a smaller fixed-point item, "the content of the
*>   argument-1 having the greatest value" (§2023:15.59.4 RV1). WiseOwl COBOL
*>   gives one value one approximation, so the four results are equal.
*> NOT PORTABLE: under native arithmetic "the characteristics and
*>   representation of the returned value are defined by the implementor"
*>   (§2023:15.4.1), who may give one value two.
*> The last two lines are values of the standard's: the sine of the
*>   argument MAX selects, no other angle. Expected values: Python decimal at
*>   420 digits, truncated to eight places by the COMPUTE.
*>   BIG-FLOAT  sin of the binary64 nearest 10**300 = -0.817881912115908...
*>              (a 34-digit rounding of that binary64 is another angle)
*>   BIG-FIXED  sin of 998999999999999998002000000000000000999, the product
*>              B * B * 999 = 0.932559711390064...
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8316A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 F  USAGE FLOAT-LONG.
01 P  PIC S9(4)V9(12).
01 W  PIC S9(4) VALUE -12.
01 B  PIC 9(18) VALUE 999999999999999999.
01 K  PIC 9(3)  VALUE 999.
01 R1 USAGE FLOAT-LONG.
01 R2 USAGE FLOAT-LONG.
01 R3 USAGE FLOAT-LONG.
01 R4 USAGE FLOAT-LONG.
01 S  PIC S9V9(8).
01 SE PIC -9.9(8).
01 N  PIC X(5).
PROCEDURE DIVISION.
MAIN.
    MOVE "EXP" TO N MOVE 17.25 TO F P
    COMPUTE R1 = FUNCTION EXP (F)
    COMPUTE R2 = FUNCTION EXP (P)
    COMPUTE R3 = FUNCTION EXP (17.25)
    COMPUTE R4 = FUNCTION EXP (FUNCTION MAX (F W))
    PERFORM SHOW
    MOVE "EXP10" TO N MOVE 3.125 TO F P
    COMPUTE R1 = FUNCTION EXP10 (F)
    COMPUTE R2 = FUNCTION EXP10 (P)
    COMPUTE R3 = FUNCTION EXP10 (3.125)
    COMPUTE R4 = FUNCTION EXP10 (FUNCTION MAX (F W))
    PERFORM SHOW
    MOVE "SIN" TO N MOVE 958.75 TO F P
    COMPUTE R1 = FUNCTION SIN (F)
    COMPUTE R2 = FUNCTION SIN (P)
    COMPUTE R3 = FUNCTION SIN (958.75)
    COMPUTE R4 = FUNCTION SIN (FUNCTION MAX (F W))
    PERFORM SHOW
    MOVE "COS" TO N MOVE 771 TO F P
    COMPUTE R1 = FUNCTION COS (F)
    COMPUTE R2 = FUNCTION COS (P)
    COMPUTE R3 = FUNCTION COS (771)
    COMPUTE R4 = FUNCTION COS (FUNCTION MAX (F W))
    PERFORM SHOW
    MOVE "TAN" TO N MOVE 282.375 TO F P
    COMPUTE R1 = FUNCTION TAN (F)
    COMPUTE R2 = FUNCTION TAN (P)
    COMPUTE R3 = FUNCTION TAN (282.375)
    COMPUTE R4 = FUNCTION TAN (FUNCTION MAX (F W))
    PERFORM SHOW
    MOVE "ACOS" TO N MOVE 0.94921875 TO F P
    COMPUTE R1 = FUNCTION ACOS (F)
    COMPUTE R2 = FUNCTION ACOS (P)
    COMPUTE R3 = FUNCTION ACOS (0.94921875)
    COMPUTE R4 = FUNCTION ACOS (FUNCTION MAX (F W))
    PERFORM SHOW
    MOVE "ASIN" TO N MOVE 0.791748046875 TO F P
    COMPUTE R1 = FUNCTION ASIN (F)
    COMPUTE R2 = FUNCTION ASIN (P)
    COMPUTE R3 = FUNCTION ASIN (0.791748046875)
    COMPUTE R4 = FUNCTION ASIN (FUNCTION MAX (F W))
    PERFORM SHOW
    MOVE 1.0E300 TO F
    COMPUTE S = FUNCTION SIN (FUNCTION MAX (F W))
    MOVE S TO SE DISPLAY "BIG-FLOAT " SE
    COMPUTE S = FUNCTION SIN (FUNCTION MAX (B * B * K W))
    MOVE S TO SE DISPLAY "BIG-FIXED " SE
    STOP RUN.
SHOW.
    IF R1 = R2 AND R1 = R3 AND R1 = R4
        DISPLAY N " ONE RESULT"
    ELSE
        DISPLAY N " NOT ONE: " R1 " " R2 " " R3 " " R4
    END-IF.
