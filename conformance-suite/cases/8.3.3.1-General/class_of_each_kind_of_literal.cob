*>--- conformance-case
*> id: class_of_each_kind_of_literal
*> rules: [GR-8.3.3.1-p1, 2014-GR-8.3.1.2-p1, 2002-GR-8.3.1.2-p1, 2014-SR-14.9.44.2-1, SR-14.9.48.3-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:8.3.3.1, §2014:8.3.1.2 and §2002:8.3.1.2: a literal is a reserved word
*> that references a figurative constant or a character-string, and "Each literal
*> possesses a class and category: alphanumeric, boolean, national, or numeric".
*> FIGURATIVE: SPACE stands where UNSTRING asks for a literal.
*> NUMERIC and ALPHANUMERIC: NU holds 7 in two digits. It is equal to the number
*> 7, and as the characters 07 it is not equal to the character 7.
*> BOOLEAN: a shorter boolean operand is extended with boolean zeros, so 1010 is
*> equal to 101; characters would be extended with spaces.
*> TAKEN AS NATIONAL and TAKEN AS ALPHANUMERIC: DISPLAY-OF takes an argument of
*> class national only, NATIONAL-OF one of class alphabetic or alphanumeric.
*> Fails if a literal is of another class or a figurative constant is no literal.
IDENTIFICATION DIVISION.
PROGRAM-ID. LITCLASS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 S PIC X(5) VALUE "AB CD".
01 P PIC X(2).
01 Q PIC X(2).
01 NU PIC 9(2) VALUE 7.
01 BO PIC 1(4) VALUE B"1010".
PROCEDURE DIVISION.
MAIN-P.
    UNSTRING S DELIMITED BY SPACE INTO P Q
    DISPLAY "FIGURATIVE " P "/" Q
    IF NU = 7 DISPLAY "NUMERIC" ELSE DISPLAY "NUMERIC WRONG" END-IF
    IF NU = "7" DISPLAY "ALPHANUMERIC WRONG" ELSE DISPLAY "ALPHANUMERIC" END-IF
    IF BO = B"101" DISPLAY "BOOLEAN" ELSE DISPLAY "BOOLEAN WRONG" END-IF
    IF FUNCTION LENGTH(FUNCTION DISPLAY-OF(N"XY")) > 0 DISPLAY "TAKEN AS NATIONAL" END-IF
    IF FUNCTION LENGTH(FUNCTION NATIONAL-OF("XY")) > 0 DISPLAY "TAKEN AS ALPHANUMERIC" END-IF
    STOP RUN.
