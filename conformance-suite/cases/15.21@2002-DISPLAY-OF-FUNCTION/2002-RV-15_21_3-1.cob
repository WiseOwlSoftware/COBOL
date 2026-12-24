*>--- conformance-case
*> id: 2002-RV-15_21_3-1
*> rules: [2002-RV-15.21.3-1, 2014-RV-15.23.3-1, RV-15.26.4-1]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> §2002:15.21.3 RV1: "A character string is returned with each national character of argument-1 converted to its
*> corresponding alphanumeric character representation, if any." The correspondence is the implementor's, but each
*> character is converted by it: the conversion of a string is the conversions of its characters, in their order. The
*> second argument is the result for a character that has no correspondence. A function that reorders, drops or repeats
*> characters, or whose result for one depends on its neighbors, prints the two strings.
*> The later texts have the same rule: §2014:15.23.3 RV1, §2023:15.26.4 RV1.
IDENTIFICATION DIVISION.
PROGRAM-ID. DISPOF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  L1 PIC 99.
01  RAB PIC X(40).
01  RJN PIC X(40).
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE FUNCTION DISPLAY-OF (N"ABCAB" "?") TO RAB
    MOVE SPACES TO RJN
    STRING FUNCTION DISPLAY-OF (N"A" "?")
        FUNCTION DISPLAY-OF (N"B" "?")
        FUNCTION DISPLAY-OF (N"C" "?")
        FUNCTION DISPLAY-OF (N"A" "?")
        FUNCTION DISPLAY-OF (N"B" "?")
        DELIMITED BY SIZE INTO RJN
    IF RAB = RJN AND RAB NOT = SPACES
        DISPLAY "EACH CHARACTER CONVERTED"
    ELSE
        DISPLAY "[" RAB "][" RJN "]"
    END-IF
    STOP RUN.
