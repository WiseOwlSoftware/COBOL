*>--- conformance-case
*> id: suite23_move_concat_control
*> rules: [SR-14.9.25.3-10, RV-15.18.4-3,
*>    RV-15.18.1-T1.2, RV-15.18.1-T1.1]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:15.18.4 RV3: "if argument-1 and all argument-2 are of class
*> alphabetic, the function will return an alphabetic value, otherwise
*> the function will return an alphanumeric value".
*> §2023:14.9.25.3 SR10: "table 16, Validity of types of MOVE
*> statements, specifies the validity of the move." It allows the move
*> of an alphanumeric item to a boolean one and to a numeric one. The
*> control of suite23-move-concat-alphabetic-to-boolean and -to-
*> numeric, whose arguments are alphabetic.
*> CONCAT(A1 X1), an alphabetic argument beside one that is not, is
*> alphanumeric too, so the same move is legal; its letters are no
*> boolean characters, so it is compiled and not executed. So is
*> CONCAT(A1 A2 X1), whose last argument alone is not alphabetic, and
*> CONCAT(X1 A1), whose first argument alone is not.
*> Fails if CONCAT of alphanumeric arguments gives a value of another
*> class, if only the first two arguments or only argument-2 are looked
*> at, or if a character is lost.
IDENTIFICATION DIVISION.
PROGRAM-ID. MOVCAT23.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A1 PIC A(2) VALUE "AB".
01 A2 PIC A(2) VALUE "CD".
01 X1 PIC X(2) VALUE "10".
01 X2 PIC X(2) VALUE "11".
01 BO PIC 1(4).
01 NU PIC 9(4).
01 E PIC ZZZ9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION CONCAT(X1 X2) TO BO
    IF BO = B"1011" DISPLAY "BOOLEAN 1011" ELSE DISPLAY "WRONG" END-IF
    IF X1 = "ZZ" MOVE FUNCTION CONCAT(A1 X1) TO BO END-IF
    IF X1 = "ZZ" MOVE FUNCTION CONCAT(A1 A2 X1) TO BO END-IF
    IF X1 = "ZZ" MOVE FUNCTION CONCAT(X1 A1) TO BO END-IF
    MOVE FUNCTION CONCAT(X1 X2) TO NU
    MOVE NU TO E
    DISPLAY "NUMERIC " E
    STOP RUN.
