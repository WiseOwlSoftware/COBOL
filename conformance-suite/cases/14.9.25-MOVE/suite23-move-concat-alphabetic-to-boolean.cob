*>--- conformance-case
*> id: suite23-move-concat-alphabetic-to-boolean
*> rules: [SR-14.9.25.3-10, RV-15.18.1-T1.1, RV-15.18.4-3]
*> flag: {kind: syntax, at: {from: 2023},
*>    why: "the value of CONCAT is of the class the MOVE syntax rule reads, alphabetic here, so the MOVE is one table 16 refuses"}
*> control: suite23_move_concat_control
*> source-format: free
*>---
*> §2023:15.18.4 RV3: "if argument-1 and all argument-2 are of class
*> alphabetic, the function will return an alphabetic value, otherwise
*> the function will return an alphanumeric value". A1 and A2 are
*> alphabetic, and so is the value.
*> §2023:14.9.25.3 SR10: "table 16, Validity of types of MOVE
*> statements, specifies the validity of the move." Row Alphabetic,
*> column Boolean: "No". A compiler that gives CONCAT an alphanumeric
*> value reports nothing.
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
    MOVE FUNCTION CONCAT(A1 A2) TO BO *> <<
    IF BO = B"1011" DISPLAY "BOOLEAN 1011" ELSE DISPLAY "WRONG" END-IF
    MOVE FUNCTION CONCAT(X1 X2) TO NU
    MOVE NU TO E
    DISPLAY "NUMERIC " E
    STOP RUN.
