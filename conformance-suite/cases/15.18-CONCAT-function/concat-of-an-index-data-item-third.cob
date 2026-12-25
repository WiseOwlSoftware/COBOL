*>--- conformance-case
*> id: concat-of-an-index-data-item-third
*> rules: [AR-15.18.3-1]
*> flag: {kind: syntax, at: {from: 2023},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: argument_types_of_2023_functions_control
*> source-format: free
*>---
*> §2023:8.4.3.2.3 SR8, a syntax rule: "Specific rules governing the number,
*> class, category, and type of argument-1 are given for intrinsic functions
*> in the definition of that intrinsic function".
*> §2023:15.18.3 AR1 is such a rule: "Argument-1 and argument-2 shall be
*> data items or literals of class alphabetic, alphanumeric, boolean,
*> numeric or national." Argument-2 may be repeated. IX, of class index, is
*> the second argument-2, and the two arguments before it are right.
*> Fails in a compiler that checks argument-1 and the first argument-2 only.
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
    MOVE FUNCTION CONCAT(AN AN IX) TO X *> <<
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
