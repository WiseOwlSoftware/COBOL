*>--- conformance-case
*> id: alphanumeric_longer_than_the_national_operand
*> rules: [2002-GR-8.8.4.1.1.5-p1, 2014-GR-8.8.4.1.1.5-p1, GR-8.8.4.2.6-p1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2002:8.8.4.1.1.5 (§2014:8.8.4.1.1.5, §2023:8.8.4.2.6): the alphanumeric operand is compared as though it were moved
*> to a national item "with the same length in terms of character positions as the alphanumeric operand". ABX is so of
*> three positions, and the national AB is extended by a national space: they are not equal, and ABX is the greater, X
*> standing after the space in UCS-4. The first line has a national operand of the three characters and is equal.
*> Fails if ABX is moved to an item of the length of the national operand: X is cut off, and the operands are equal.
IDENTIFICATION DIVISION.
PROGRAM-ID. ANLONGER.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER. SUITE-COMPUTER
    PROGRAM COLLATING SEQUENCE FOR NATIONAL IS UCS.
SPECIAL-NAMES.
    ALPHABET UCS FOR NATIONAL IS UCS-4.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X3 PIC X(3) VALUE "ABX".
01 N2 PIC N(2) VALUE N"AB".
01 N3 PIC N(3) VALUE N"ABX".
PROCEDURE DIVISION.
MAIN-P.
    IF X3 = N3 DISPLAY "ABX = ABX" ELSE DISPLAY "ABX NOT = ABX" END-IF
    IF X3 = N2 DISPLAY "ABX = AB" ELSE DISPLAY "ABX NOT = AB" END-IF
    IF N2 = X3 DISPLAY "AB = ABX" ELSE DISPLAY "AB NOT = ABX" END-IF
    IF X3 > N2 DISPLAY "ABX > AB" ELSE DISPLAY "ABX NOT > AB" END-IF
    IF N2 < X3 DISPLAY "AB < ABX" ELSE DISPLAY "AB NOT < ABX" END-IF
    STOP RUN.
END PROGRAM ANLONGER.
