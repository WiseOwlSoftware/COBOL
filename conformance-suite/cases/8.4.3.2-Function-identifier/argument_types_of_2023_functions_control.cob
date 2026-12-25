*>--- conformance-case
*> id: argument_types_of_2023_functions_control
*> rules: [SR-8.4.3.2.3-8, AR-15.18.3-3, AR-15.19.3-3, AR-15.19.3-9,
*>    AR-15.19.3-8, AR-15.19.3-7, AR-15.37.3-1, AR-15.37.3-2,
*>    AR-15.37.3-3, AR-15.65.3-1, AR-15.18.3-1]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:8.4.3.2.3 SR8, a syntax rule: "Specific rules governing the number,
*> class, category, and type of argument-1 are given for intrinsic functions
*> in the definition of that intrinsic function".
*> Each function has arguments of a class and a type it takes. The tests that
*> name this one as their control put another argument in the place of one of
*> them.
*> With 1 match to ignore FIND-STRING finds no other B, so its value is 0
*> (§2023:15.37.4 RV2, RV3).
*> Fails if a legal argument is refused.
IDENTIFICATION DIVISION.
PROGRAM-ID. ARGTYP23.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 AN PIC X(2) VALUE "AB".
01 NA PIC N(2) VALUE N"AB".
01 V PIC 9V9 VALUE 1.5.
01 I PIC 99 VALUE 12.
01 IX USAGE INDEX.
01 X PIC X(4).
01 N PIC N(2).
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION CONCAT(AN I) TO X
    DISPLAY "CONCAT      " X
    MOVE FUNCTION CONVERT("4142" HEX ANUM) TO X
    DISPLAY "CONVERT HEX " X
    MOVE FUNCTION CONVERT(AN ANUM NAT) TO N
    IF N = NA DISPLAY "CONVERT NAT" ELSE DISPLAY "WRONG" END-IF
    COMPUTE E = FUNCTION MOD(FUNCTION LENGTH(FUNCTION CONVERT(AN ANY ANUM HEX)) 2)
    DISPLAY "CONVERT ANY " E
    COMPUTE E = FUNCTION FIND-STRING(AN "B")
    DISPLAY "FIND-STRING " E
    COMPUTE E = FUNCTION FIND-STRING(AN "B" 1)
    DISPLAY "FIND-STRING " E
    MOVE SPACES TO X
    MOVE FUNCTION MODULE-NAME(CURRENT) TO X
    IF X NOT = SPACES DISPLAY "MODULE-NAME" ELSE DISPLAY "WRONG" END-IF
    STOP RUN.
