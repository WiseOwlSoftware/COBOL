*>--- conformance-case
*> id: highest-algebraic-of-an-expression
*> rules: [AR-15.43.3-1, 2014-AR-15.39.2-1, 2002-AR-15.33.2-1]
*> flag: {kind: syntax, at: {from: 2002},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: argument_classes_control
*> source-format: free
*>---
*> §2002:8.4.2.2.2 SR6, §2014:8.4.2.2.2 SR8 and §2023:8.4.3.2.3 SR8, a syntax
*> rule: "Specific rules governing the number, class, category, and type of
*> argument-1 are given for intrinsic functions in the definition of that
*> intrinsic function".
*> §2002:15.33.2 AR1 is such a rule: "Argument-1 shall be a data item of
*> category numeric or numeric-edited and shall not be an integer or numeric
*> function." R + 1 is an arithmetic expression, which names a data item and
*> is none.
*> Fails if the description of R is taken for that of the argument.
IDENTIFICATION DIVISION.
PROGRAM-ID. ARGCLS02.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 AN PIC X(4) VALUE "1010".
01 BO PIC 1(4) VALUE B"1010".
01 NA PIC N(2) VALUE N"AB".
01 R PIC S9V9 VALUE -1.5.
01 I PIC 9(4) VALUE 1010.
01 E PIC -(4)9.9.
01 X PIC X(2).
01 N PIC N(4).
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE E = FUNCTION FRACTION-PART(R)
    DISPLAY "FRACTION-PART      " E
    COMPUTE E = FUNCTION INTEGER-OF-BOOLEAN(BO)
    DISPLAY "INTEGER-OF-BOOLEAN " E
    COMPUTE E = FUNCTION LENGTH("5")
    DISPLAY "LENGTH             " E
    COMPUTE E = FUNCTION MOD(I 3)
    DISPLAY "MOD                " E
    COMPUTE E = FUNCTION NUMVAL-F("12")
    DISPLAY "NUMVAL-F           " E
    COMPUTE E = FUNCTION HIGHEST-ALGEBRAIC(R + 1) *> <<
    DISPLAY "HIGHEST-ALGEBRAIC  " E
    COMPUTE E = FUNCTION LOWEST-ALGEBRAIC(R)
    DISPLAY "LOWEST-ALGEBRAIC   " E
    MOVE FUNCTION DISPLAY-OF(NA) TO X
    DISPLAY "DISPLAY-OF         " X
    MOVE FUNCTION DISPLAY-OF(NA "?") TO X
    DISPLAY "DISPLAY-OF         " X
    MOVE FUNCTION NATIONAL-OF(AN) TO N
    IF N = N"1010" DISPLAY "NATIONAL-OF" ELSE DISPLAY "WRONG" END-IF
    MOVE FUNCTION NATIONAL-OF(AN N"?") TO N
    IF N = N"1010" DISPLAY "NATIONAL-OF" ELSE DISPLAY "WRONG" END-IF
    STOP RUN.
