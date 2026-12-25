*>--- conformance-case
*> id: table_ordering_functions_by_class
*> rules: [2002-RV-15.5-T22.52, 2014-RV-15.6-T22.59, RV-15.6-T21.64,
*>    2002-RV-15.5-T22.53, 2014-RV-15.6-T22.60, RV-15.6-T21.65,
*>    2002-RV-15.5-T22.54, 2014-RV-15.6-T22.61, RV-15.6-T21.66,
*>    2002-RV-15.5-T22.42, RV-15.6-T21.53, RV-15.6-T21.57, 2002-RV-15.5-T22.8,
*>    2014-RV-15.6-T22.8, RV-15.6-T21.9, 2002-RV-15.5-T22.9,
*>    2014-RV-15.6-T22.9, RV-15.6-T21.10, RV-15.15.1-p1, 2014-RV-15.14-p1,
*>    2002-RV-15.13-p1, 2014-RV-15.6-T22.49, 2014-RV-15.6-T22.53]
*> accept: {from: 2002}
*> source-format: free
*>---
*> Table 21 of §2023:15.6 (table 22 of §2014:15.6 and §2002:15.5) lists
*> Alph1, Anum1 and Nat1 for ORD, MAX, MIN, ORD-MAX and ORD-MIN, and Ind1
*> and Num1 for the last four.
*> The program collating sequences fix the order. The alphanumeric one
*> begins "ZYXWB", so B is at position 5 and is greater than X; the
*> national one begins N"DCBA", so B is at position 3 and is less than A. A
*> compiler that orders by the native sequence, or a national argument by
*> the alphanumeric one, gives other values.
*> FACTORIAL takes an integer, and "A numeric function shall not be
*> specified where an integer operand is required" (§2023:8.4.3.2.3 SR11),
*> so ORD is an integer function: 5! = 120, 3! = 6. DISPLAY-OF takes an
*> argument of class national only (§2023:15.26.3 AR1), so MAX and MIN of
*> national arguments are national functions.
*> CHAR is the character at a position of the alphanumeric sequence, W at
*> 4, of usage display and one character long; CHAR-NATIONAL that of the
*> national one, C at 2, of class national.
*> The index data items hold occurrences 3 and 7. Which of them is the
*> greater is the implementor's, so their relation says what is expected.
IDENTIFICATION DIVISION.
PROGRAM-ID. TABORD02.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER.
    PROGRAM COLLATING SEQUENCE
        FOR ALPHANUMERIC IS ALPH-SEQ
        FOR NATIONAL IS NAT-SEQ.
SPECIAL-NAMES.
    ALPHABET ALPH-SEQ FOR ALPHANUMERIC IS "ZYXWB"
    ALPHABET NAT-SEQ FOR NATIONAL IS N"DCBA".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G.
    05 T PIC X OCCURS 9 INDEXED BY IX.
01 I1 USAGE INDEX.
01 I2 USAGE INDEX.
01 IHI PIC 9.
01 ILO PIC 9.
01 A1 PIC A VALUE "X".
01 A2 PIC A VALUE "B".
01 X1 PIC X VALUE "X".
01 X2 PIC X VALUE "B".
01 N1 PIC N VALUE N"A".
01 N2 PIC N VALUE N"B".
01 X PIC X.
01 E PIC ZZ9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION FACTORIAL(FUNCTION ORD(A2)) TO E
    DISPLAY "ORD ALPHABETIC " E
    MOVE FUNCTION FACTORIAL(FUNCTION ORD(X2)) TO E
    DISPLAY "ORD ALPHANUMERIC " E
    MOVE FUNCTION FACTORIAL(FUNCTION ORD(N2)) TO E
    DISPLAY "ORD NATIONAL " E
    MOVE FUNCTION MAX(A1 A2) TO X
    DISPLAY "MAX ALPHABETIC " X
    MOVE FUNCTION MIN(A1 A2) TO X
    DISPLAY "MIN ALPHABETIC " X
    MOVE FUNCTION MAX(X1 X2) TO X
    DISPLAY "MAX ALPHANUMERIC " X
    MOVE FUNCTION MIN(X1 X2) TO X
    DISPLAY "MIN ALPHANUMERIC " X
    MOVE FUNCTION DISPLAY-OF(FUNCTION MAX(N2 N1)) TO X
    DISPLAY "MAX NATIONAL " X
    MOVE FUNCTION DISPLAY-OF(FUNCTION MIN(N1 N2)) TO X
    DISPLAY "MIN NATIONAL " X
    MOVE FUNCTION ORD-MAX(A1 A2) TO E
    DISPLAY "ORD-MAX ALPHABETIC " E
    MOVE FUNCTION ORD-MIN(A2 A1) TO E
    DISPLAY "ORD-MIN ALPHABETIC " E
    MOVE FUNCTION ORD-MAX(X1 X1 X2) TO E
    DISPLAY "ORD-MAX ALPHANUMERIC " E
    MOVE FUNCTION ORD-MIN(X2 X2 X1) TO E
    DISPLAY "ORD-MIN ALPHANUMERIC " E
    MOVE FUNCTION ORD-MAX(N2 N2 N1) TO E
    DISPLAY "ORD-MAX NATIONAL " E
    MOVE FUNCTION ORD-MIN(N1 N1 N2) TO E
    DISPLAY "ORD-MIN NATIONAL " E
    MOVE FUNCTION ORD-MAX(-7 2.5 -3) TO E
    DISPLAY "ORD-MAX NUMERIC " E
    MOVE FUNCTION ORD-MIN(2.5 -3 -7) TO E
    DISPLAY "ORD-MIN NUMERIC " E
    MOVE FUNCTION DISPLAY-OF(FUNCTION NATIONAL-OF(FUNCTION CHAR(4))) TO X
    DISPLAY "CHAR " X
    MOVE FUNCTION LENGTH(FUNCTION CHAR(4)) TO E
    DISPLAY "CHAR LENGTH " E
    MOVE FUNCTION DISPLAY-OF(FUNCTION CHAR-NATIONAL(2)) TO X
    DISPLAY "CHAR-NATIONAL " X
    SET IX TO 3
    SET I1 TO IX
    SET IX TO 7
    SET I2 TO IX
    IF I1 > I2
        MOVE 1 TO IHI
        MOVE 2 TO ILO
    ELSE
        MOVE 2 TO IHI
        MOVE 1 TO ILO
    END-IF
    IF FUNCTION ORD-MAX(I1 I2) = IHI AND FUNCTION ORD-MIN(I1 I2) = ILO
        DISPLAY "INDEXES ORDERED AS THEY COMPARE"
    ELSE
        DISPLAY "INDEXES ORDERED OTHERWISE"
    END-IF
    STOP RUN.
