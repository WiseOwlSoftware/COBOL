*>--- conformance-case
*> id: trim_of_one_character_at_run_time
*> rules: [AR-15.96.3-2]
*> accept: {from: 2023}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> §2023:15.96.3 AR2: argument-2 "shall be a single character", of class
*> alphabetic or alphanumeric with an alphanumeric argument-1 and of class
*> national with a national one. The length L of the reference modifications is
*> known only when the program runs. An argument that breaks the rule is an
*> incorrect value: EC-ARGUMENT-FUNCTION (§2023:15.3 p5).
*> The second argument-2 of a reference is one too.
*> Fails if two characters are taken as the first of them, or as a string to
*> trim, or if one character is refused.
*> NONE: the inner TRIM gives a string of length zero (§2023:15.96.4 RV4),
*> which is no single character either. Fails if it trims nothing in silence.
>>TURN EC-ARGUMENT-FUNCTION CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. TRIMONE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(5) VALUE "abcba".
01 A PIC X(2) VALUE "ab".
01 XN PIC N(5) VALUE N"abcba".
01 AN PIC N(2) VALUE N"ab".
01 SP PIC X(3) VALUE SPACES.
01 L PIC 9 VALUE 1.
01 R PIC X(5).
01 RN PIC N(5).
PROCEDURE DIVISION.
DECLARATIVES.
H SECTION.
    USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
H-P.
    DISPLAY "  " FUNCTION EXCEPTION-STATUS.
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    MOVE FUNCTION TRIM(X A(1:L)) TO R
    DISPLAY "ONE " R
    MOVE FUNCTION TRIM(XN AN(1:L)) TO RN
    IF RN = N"bcb" DISPLAY "ONE NATIONAL" ELSE DISPLAY "WRONG" END-IF
    MOVE 2 TO L
    DISPLAY "TWO"
    MOVE FUNCTION TRIM(X A(1:L)) TO R
    DISPLAY "TWO NATIONAL"
    MOVE FUNCTION TRIM(XN AN(1:L)) TO RN
    DISPLAY "TWO IN THE SECOND"
    MOVE FUNCTION TRIM(X "c" A(1:L)) TO R
    DISPLAY "NONE"
    MOVE FUNCTION TRIM(X FUNCTION TRIM(SP)) TO R
    DISPLAY "END"
    STOP RUN.
