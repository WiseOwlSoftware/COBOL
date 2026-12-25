*>--- conformance-case
*> id: argument_classes_control
*> rules: [2002-SR-8.4.2.2.2-6, 2014-SR-8.4.2.2.2-8, SR-8.4.3.2.3-8]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2002:8.4.2.2.2 SR6, §2014:8.4.2.2.2 SR8 and §2023:8.4.3.2.3 SR8, a syntax
*> rule: "Specific rules governing the number, class, category, and type of
*> argument-1 are given for intrinsic functions in the definition of that
*> intrinsic function".
*> Each function has an argument of a class it takes. The tests that name
*> this one as their control put an argument of another class, category or
*> type in the place of one of them.
*> 1010 is 336 * 3 + 2, and the bits 1010 are the integer 10.
*> Fails if one of the legal arguments is refused.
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
    COMPUTE E = FUNCTION HIGHEST-ALGEBRAIC(R)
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
