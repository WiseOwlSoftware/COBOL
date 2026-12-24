*>--- conformance-case
*> id: pb5744-flag-native-arithmetic-compared-and-function
*> rules: [2002-GR-7.2.12.3-1, 2002-GR-7.2.12.3-2, 2002-GR-7.2.12.3-3,
*>    2014-GR-7.3.13.3-1, 2014-GR-7.3.13.3-2]
*> accept: [2002, 2014]
*> requires: [2002-B.3-4, 2014-A.3-10, 2014-A.4.2]
*> source-format: free
*>---
*> kb/Work PB5744. §2002:7.2.12.3 GR2 enables flagging of "any operation that uses or has the potential to use native
*> arithmetic" while standard arithmetic is in effect. Two operations of that kind are not statements: a numeric function
*> with an operand of usage binary-long (§2002:8.8.1.3: such an operand is "an operand in ... certain integer and numeric
*> functions", so native arithmetic is used), and an arithmetic expression of ONE operand compared by a relation
*> (§2002:8.8.1.3.1, the NOTE of its first rule, "IF (A = 1)"). Both are flagged and neither changes the program: B = -3, so
*> FUNCTION ABS(B) = 3 (R = 03) and the comparison B = -3 is true.
*>
*> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN: "03" then "EQ".
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5744FN.
OPTIONS.
    ARITHMETIC IS STANDARD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B USAGE BINARY-LONG VALUE -3.
01 R PIC 99 VALUE 0.
01  R-E PIC Z9.
PROCEDURE DIVISION.
MAIN-PARA.
>>FLAG-NATIVE-ARITHMETIC ON
    MOVE FUNCTION ABS(B) TO R
    MOVE R TO R-E
    DISPLAY R-E
    IF B = -3
        DISPLAY "EQ"
    END-IF
    STOP RUN.
