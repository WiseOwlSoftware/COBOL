*>--- conformance-case
*> id: case_functions_follow_the_locale_classes
*> rules: [RV-15.57.4-3, RV-15.97.4-3, 2014-RV-15.53.3-3, 2014-RV-15.90.3-3]
*> accept: {from: 2014}
*> requires: [A.4.9]
*> source-format: free
*> portable: unverified
*>---
*> Unverified: it waits for PB9016. The program is portable, and WiseOwl fails it until that change is merged: under a locale
*> the case functions and the class conditions read two tables.
*> §2014:15.53.3 RV3 and §2014:15.90.3 RV3: when a locale is in effect for character classification, the correspondence of the
*> letters "is determined from locale category LC_CTYPE". The class conditions ALPHABETIC-LOWER and ALPHABETIC-UPPER read the
*> same category of the same locale (§2014:12.3.5.3 GR7). In it (ISO/IEC 9945, §2014:8.2) the conversion to uppercase names
*> characters of the lowercase class and gives characters of the uppercase class, and the conversion to lowercase the reverse.
*> So for each character that UPPER-CASE changes into one character, the character is ALPHABETIC-LOWER and the result is
*> ALPHABETIC-UPPER; for LOWER-CASE the other way round. No mapping needs to be known. The program takes every character of the
*> national set. Not shown, because it is the locale's: which letter a given letter becomes.
>>TURN EC-ARGUMENT-FUNCTION CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. CASELOC.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER. SUITE-COMPUTER
    CHARACTER CLASSIFICATION IS SYSTEM-DEFAULT SYSTEM-DEFAULT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 C PIC N USAGE NATIONAL.
01 D PIC N(3) USAGE NATIONAL.
01 D1 PIC N USAGE NATIONAL.
01 N PIC 9(9) VALUE 1.
01 PLACE PIC 9(9) VALUE 1.
01 BAD-UP PIC 9(9) VALUE 0.
01 BAD-LO PIC 9(9) VALUE 0.
PROCEDURE DIVISION.
M1.
    PERFORM UNTIL PLACE = 0
        MOVE N TO PLACE
        CALL "NATCHAR" USING PLACE C
        IF PLACE > 0 PERFORM ONE-CHAR END-IF
        ADD 1 TO N
    END-PERFORM
    IF N > 2 AND BAD-UP = 0
        DISPLAY "UPPER-CASE FOLLOWS LC_CTYPE" ELSE DISPLAY "UPPER-CASE DOES NOT" END-IF
    IF N > 2 AND BAD-LO = 0
        DISPLAY "LOWER-CASE FOLLOWS LC_CTYPE" ELSE DISPLAY "LOWER-CASE DOES NOT" END-IF
    STOP RUN.
ONE-CHAR.
    MOVE FUNCTION UPPER-CASE (C) TO D
    MOVE D (1:1) TO D1
    IF D (2:2) = SPACES AND D1 NOT = C
       AND (C IS NOT ALPHABETIC-LOWER OR D1 IS NOT ALPHABETIC-UPPER)
        ADD 1 TO BAD-UP
    END-IF
    MOVE FUNCTION LOWER-CASE (C) TO D
    MOVE D (1:1) TO D1
    IF D (2:2) = SPACES AND D1 NOT = C
       AND (C IS NOT ALPHABETIC-UPPER OR D1 IS NOT ALPHABETIC-LOWER)
        ADD 1 TO BAD-LO
    END-IF.
END PROGRAM CASELOC.
IDENTIFICATION DIVISION.
PROGRAM-ID. NATCHAR.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC 9(9).
01 C PIC N USAGE NATIONAL.
PROCEDURE DIVISION USING R C.
DECLARATIVES.
D1 SECTION.
    USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
D1-P.
    MOVE 0 TO R
    EXIT PROGRAM.
END DECLARATIVES.
MAIN-S SECTION.
M1.
    MOVE FUNCTION CHAR-NATIONAL (R) TO C
    EXIT PROGRAM.
END PROGRAM NATCHAR.
