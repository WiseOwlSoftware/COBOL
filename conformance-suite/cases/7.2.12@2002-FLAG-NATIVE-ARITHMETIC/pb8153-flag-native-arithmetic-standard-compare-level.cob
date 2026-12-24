*>--- conformance-case
*> id: pb8153-flag-native-arithmetic-standard-compare-level
*> rules: [2002-GR-7.2.12.3-2, 2014-GR-7.3.13.3-2]
*> accept: [2002, 2014]
*> requires: [2002-B.3-4, 2002-B.3-8, 2014-A.3-10, 2014-A.3-19, 2014-A.4.2]
*> source-format: free
*>---
*> kb/Work PB8153. The ordering level of STANDARD-COMPARE, argument-4, is flagged whether or not ordering-name-1 is written before
*> it. §2002:15.69.1 prints "( argument-1 argument-2 [ ordering-name-1 ] [ argument-4 ] )", and §2002:7.2.12.3 GR2 flags "any
*> operation that uses or has the potential to use native arithmetic" while standard arithmetic is in effect; the level is an
*> integer expression whose operand B has the usage binary-long. Neither flag changes the program.
*> EXPECTED: at level 1 "abc" and "ABD" differ in their base letters, c before d, so both calls return "<".
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8153L.
OPTIONS.
    ARITHMETIC IS STANDARD.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ORDER TABLE ORD-T IS "ISO 14651_2020_TABLE1".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B USAGE BINARY-LONG VALUE 1.
01 F PIC X(3) VALUE "abc".
01 G PIC X(3) VALUE "ABD".
PROCEDURE DIVISION.
MAIN-PARA.
>>FLAG-NATIVE-ARITHMETIC ON
    DISPLAY FUNCTION STANDARD-COMPARE(F G ORD-T B)
    DISPLAY FUNCTION STANDARD-COMPARE(F G B)
    STOP RUN.
