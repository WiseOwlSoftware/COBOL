*>--- conformance-case
*> id: pb8153-flag-native-arithmetic-standard-compare-level
*> rules: [2002-GR-7.2.12.3-2, 2014-GR-7.3.13.3-2]
*> accept: [2002, 2014]
*> requires: [A.3-16, A.3-25, A.4.9, arithmetic-standard-2002]
*> source-format: free
*>---
*> kb/Work PB8153. The ordering level of STANDARD-COMPARE, argument-4, is flagged whether or not ordering-name-1 is written before
*> it. §2002:15.69.1 prints "( argument-1 argument-2 [ ordering-name-1 ] [ argument-4 ] )", and §2002:7.2.12.3 GR2 flags "any
*> operation that uses or has the potential to use native arithmetic" while standard arithmetic is in effect; the level is an
*> integer expression whose operand B has the usage binary-long. Neither flag changes the program.
*> EXPECTED: the order of two different values is the table's own, so each call is made before the directive and again after it,
*> and gives the same answer; and a value and itself compare "=" at every level of every table (§2002:15.69.3 RV6).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8153L.
OPTIONS.
    ARITHMETIC IS STANDARD.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ORDER TABLE ORD-T IS SUITE-ORDER-TABLE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B USAGE BINARY-LONG VALUE 1.
01 F PIC X(3) VALUE "abc".
01 G PIC X(3) VALUE "ABD".
01 R1 PIC X.
01 R2 PIC X.
01 S1 PIC X.
01 S2 PIC X.
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE FUNCTION STANDARD-COMPARE(F G ORD-T B) TO R1
    MOVE FUNCTION STANDARD-COMPARE(F G B) TO R2
>>FLAG-NATIVE-ARITHMETIC ON
    MOVE FUNCTION STANDARD-COMPARE(F G ORD-T B) TO S1
    MOVE FUNCTION STANDARD-COMPARE(F G B) TO S2
    IF S1 = R1 DISPLAY "SAME WITH THE NAME" ELSE DISPLAY "CHANGED WITH THE NAME" END-IF
    IF S2 = R2 DISPLAY "SAME WITHOUT THE NAME" ELSE DISPLAY "CHANGED WITHOUT THE NAME" END-IF
    DISPLAY FUNCTION STANDARD-COMPARE(F F ORD-T B)
    DISPLAY FUNCTION STANDARD-COMPARE(F F B)
    STOP RUN.
