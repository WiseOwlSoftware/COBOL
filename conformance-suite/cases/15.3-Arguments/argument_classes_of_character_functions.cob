*>--- conformance-case
*> id: argument_classes_of_character_functions
*> rules: [AR-15.3-1, AR-15.3-2, AR-15.3-p2, AR-15.37.3-2,
*>    AR-15.87.3-2, AR-15.93.3-1, AR-15.96.3-2, RV-15.97.4-1, RV-15.6-T21.31,
*>    RV-15.6-T21.81, RV-15.6-T21.90, AR-15.87.3-1]
*> accept: {from: 2023}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> §2023:15.3 AR1: an alphabetic item, and an alphanumeric literal of
*> letters only, are alphabetic arguments; AR2: an alphabetic or
*> alphanumeric item, or an alphanumeric literal, is an alphanumeric
*> one, and "Strongly-typed group items are treated as though they were
*> of class and category alphanumeric". UPPER-CASE takes each (UP
*> lines). The same section names the keyword and the type declaration
*> among the arguments: TRIM with LEADING and LENGTH of a type-name of
*> four characters.
*> §2023:15.97.4 RV1: the lowercase letters become uppercase, and the
*> digits, the hyphen and the uppercase letters stay.
*> §2023:15.37.3 AR2 and §2023:15.87.3 AR2: with argument-1 of class
*> alphabetic or alphanumeric the others are of either class, with
*> argument-1 national they are national. FIND-STRING gives the
*> position; SUBSTITUTE replaces, with FIRST or LAST one occurrence.
*> §2023:15.93.3 AR1: TEST-NUMVAL takes an alphanumeric or national
*> literal or item; it gives 0 for a valid number, and the position of
*> the first character in error: 2 in 1A2, 3 in 1 2 (§2023:15.93.4
*> RV1b1).
*> §2023:15.96.3 AR2: argument-2 of TRIM is a single character,
*> alphabetic or alphanumeric when argument-1 is of either class and
*> national when it is national. One of two characters, given by a
*> length that is known only at run time, is an incorrect argument: EC-
*> ARGUMENT-FUNCTION is set to exist (§2023:15.3).
*> Fails if one of the classes is refused, or if two characters are
*> taken as the character to trim.
>>TURN EC-ARGUMENT-FUNCTION CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. ARGCLASS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T4 IS TYPEDEF PIC X(4).
01 ST IS TYPEDEF STRONG.
  05 ST1 PIC X(2).
  05 ST2 PIC 9(2).
01 SG TYPE ST.
01 A4 PIC A(4) VALUE "abCa".
01 A1 PIC A VALUE "b".
01 AX PIC A VALUE "x".
01 X5 PIC X(5) VALUE "a1b1c".
01 XX PIC X(6) VALUE "xx-1xx".
01 N3 PIC N(3) VALUE N"abc".
01 NB PIC N VALUE N"b".
01 NX PIC N(5) VALUE N"xx-xx".
01 NUM-X PIC X(3) VALUE "1A2".
01 NUM-N PIC N(3) VALUE N" -7".
01 TWO PIC X(2) VALUE "xx".
01 L PIC 9.
01 E PIC Z9.
01 R PIC X(12).
PROCEDURE DIVISION.
DECLARATIVES.
H SECTION.
    USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
H-P.
    DISPLAY "INCORRECT".
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    MOVE "gr" TO ST1 OF SG
    MOVE 12 TO ST2 OF SG
    MOVE FUNCTION UPPER-CASE(A4) TO R DISPLAY "UP   " R
    MOVE FUNCTION UPPER-CASE("lit") TO R DISPLAY "UP   " R
    MOVE FUNCTION UPPER-CASE("l-1T") TO R DISPLAY "UP   " R
    MOVE FUNCTION UPPER-CASE(X5) TO R DISPLAY "UP   " R
    MOVE FUNCTION UPPER-CASE(SG) TO R DISPLAY "UP   " R
    MOVE FUNCTION LENGTH(T4) TO E DISPLAY "TYPE " E
    MOVE FUNCTION FIND-STRING(A4 "C") TO E DISPLAY "FIND " E
    MOVE FUNCTION FIND-STRING(X5 A1) TO E DISPLAY "FIND " E
    MOVE FUNCTION FIND-STRING(N3 NB) TO E DISPLAY "FIND " E
    MOVE FUNCTION SUBSTITUTE(A4 "a" "-1") TO R DISPLAY "SUB  " R
    MOVE FUNCTION SUBSTITUTE(X5 A1 A4) TO R DISPLAY "SUB  " R
    MOVE FUNCTION DISPLAY-OF(FUNCTION SUBSTITUTE(N3 NB N"--")) TO R
    DISPLAY "SUB  " R
    MOVE FUNCTION SUBSTITUTE(X5 FIRST A1 "-") TO R DISPLAY "SUB  " R
    MOVE FUNCTION DISPLAY-OF(FUNCTION SUBSTITUTE(NX LAST N"x" N"y"))
        TO R
    DISPLAY "SUB  " R
    MOVE FUNCTION DISPLAY-OF(FUNCTION SUBSTITUTE(N"AB*" N"*" N"C"))
        TO R
    DISPLAY "SUB  " R
    MOVE FUNCTION TEST-NUMVAL("12.5") TO E DISPLAY "TEST " E
    MOVE FUNCTION TEST-NUMVAL(NUM-X) TO E DISPLAY "TEST " E
    MOVE FUNCTION TEST-NUMVAL(N"1 2") TO E DISPLAY "TEST " E
    MOVE FUNCTION TEST-NUMVAL(NUM-N) TO E DISPLAY "TEST " E
    MOVE FUNCTION TRIM(XX LEADING "x") TO R DISPLAY "TRIM " R
    MOVE FUNCTION TRIM(XX AX) TO R DISPLAY "TRIM " R
    MOVE FUNCTION TRIM(A4 "a") TO R DISPLAY "TRIM " R
    MOVE FUNCTION DISPLAY-OF(FUNCTION TRIM(NX N"x")) TO R
    DISPLAY "TRIM " R
    MOVE FUNCTION TRIM(XX LEADING AX) TO R DISPLAY "TRIM " R
    MOVE FUNCTION DISPLAY-OF(FUNCTION TRIM(NX TRAILING N"x")) TO R
    DISPLAY "TRIM " R
    MOVE 1 TO L
    MOVE FUNCTION TRIM(XX TWO (1:L)) TO R DISPLAY "TRIM " R
    MOVE 2 TO L
    MOVE FUNCTION TRIM(XX TWO (1:L)) TO R
    DISPLAY "END"
    STOP RUN.
