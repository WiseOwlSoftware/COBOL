*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb5600-flag-native-arithmetic-onoff
*> rules: [2002-FMT-7.2.12.1, 2002-SR-7.2.12.2-1, 2002-GR-7.2.12.3-1, 2002-GR-7.2.12.3-2, 2002-GR-7.2.12.3-3, 2002-GR-7.2.3-4]
*> accept: [2002]
*> portable: unverified
*>---
*> kb/Work PB5600. The FLAG-NATIVE-ARITHMETIC directive of §2002:7.2.12 prints `>> FLAG-NATIVE-ARITHMETIC { ON | OFF }`
*> (ON not underlined, hence optional and the default of its braces, §2002:5.1.5.2), may be written only between
*> statements in the procedure division (§2002:7.2.12.2 SR1) and asks for a warning mechanism (GR1) that flags an
*> arithmetic operation using native arithmetic while standard arithmetic is in effect (GR2): ARITHMETIC IS STANDARD
*> is specified here, and B, described with usage binary-long, is an operand for which "the techniques used shall be
*> those specified for native arithmetic" (§2002:8.8.1.3), so ADD B TO R is flagged while ON is in force and not once OFF
*> is (GR3). A warning never changes the result: ADD B TO R makes R = 0 + 7 = 07, and ADD 1 TO R makes R = 08.
*>
*> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN: "07" then "08".
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5600FN.
OPTIONS.
    ARITHMETIC IS STANDARD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B USAGE BINARY-LONG VALUE 7.
01 R PIC 99 VALUE 0.
PROCEDURE DIVISION.
MAIN-PARA.
>>FLAG-NATIVE-ARITHMETIC ON
    ADD B TO R
    DISPLAY R
>>FLAG-NATIVE-ARITHMETIC OFF
    ADD 1 TO R
    DISPLAY R
>>FLAG-NATIVE-ARITHMETIC
    GOBACK.
END PROGRAM PB5600FN.
*>--- test
*> id: pb5600-flag-native-arithmetic-option-word
*> rules: [2002-FMT-7.2.12.1, 2002-SR-7.2.2-4]
*> portable: unverified
*>---
*> kb/Work PB5600. §2002:7.2.12.1 prints the FLAG-NATIVE-ARITHMETIC format as `{ ON | OFF }` and nothing else (it selects
*> no option, unlike FLAG-85), and §2002:7.2.2 SR4 lets only space characters and an optional inline comment follow a
*> directive in free form. `>>FLAG-NATIVE-ARITHMETIC ALL ON` writes ALL where the format has no place for it, so the
*> directive is malformed (COBOL1622); it was accepted in silence before kb/Work PB5600.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5600N2.
PROCEDURE DIVISION.
>>FLAG-NATIVE-ARITHMETIC ALL ON
    DISPLAY "B"
    STOP RUN.
*>--- test
*> id: pb5744-flag-native-arithmetic-compared-and-function
*> rules: [2002-GR-7.2.12.3-1, 2002-GR-7.2.12.3-2, 2002-GR-7.2.12.3-3]
*> accept: [2002]
*> portable: unverified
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
PROCEDURE DIVISION.
MAIN-PARA.
>>FLAG-NATIVE-ARITHMETIC ON
    MOVE FUNCTION ABS(B) TO R
    DISPLAY R
    IF B = -3
        DISPLAY "EQ"
    END-IF
    GOBACK.
END PROGRAM PB5744FN.
