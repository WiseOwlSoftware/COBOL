*>--- conformance-case
*> id: argument_classes_control
*> rules: [2002-SR-8.4.2.2.2-6, 2014-SR-8.4.2.2.2-8, SR-8.4.3.2.3-8,
*>    AR-15.42.3-1, 2014-AR-15.38.2-1, 2002-AR-15.32.2-1, AR-15.45.3-1,
*>    2014-AR-15.41.2-1, 2002-AR-15.35.2-1, AR-15.50.3-1,
*>    2014-AR-15.46.2-1, 2002-AR-15.39.2-1, AR-15.64.3-1,
*>    2014-AR-15.60.2-1, 2002-AR-15.52.2-1, AR-15.69.3-1,
*>    2014-AR-15.64.2-1, 2002-AR-15.56.2-1, AR-15.43.3-1,
*>    2014-AR-15.39.2-1, 2002-AR-15.33.2-1, AR-15.58.3-1,
*>    2014-AR-15.54.2-1, 2002-AR-15.46.2-1, AR-15.26.3-1,
*>    2014-AR-15.23.2-1, 2002-AR-15.21.2-1, AR-15.26.3-2,
*>    2014-AR-15.23.2-2, 2002-AR-15.21.2-2, AR-15.66.3-1,
*>    2014-AR-15.61.2-1, 2002-AR-15.53.2-1, AR-15.66.3-2,
*>    2014-AR-15.61.2-2, 2002-AR-15.53.2-2]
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
