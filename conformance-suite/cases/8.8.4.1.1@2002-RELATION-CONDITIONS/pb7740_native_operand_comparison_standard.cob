*>--- conformance-case
*> id: pb7740_native_operand_comparison_standard
*> rules: [2002-GR-8.8.4.1.1.3-p1, 2014-GR-8.8.4.1.1.3-p3]
*> accept: [2002, 2014]
*> requires: [2002-B.3-4, 2002-B.3-5, 2014-A.3-10, 2014-A.3-16, 2014-A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB7740. Under ARITHMETIC IS STANDARD, "when one or both of the operands is an operand for which native arithmetic
*> applies, the comparison proceeds by the rules of native arithmetic regardless of the mode of arithmetic in effect"
*> (2002 8.8.4.1.1.3; 2014 8.8.4.1.1.3 the same). Native arithmetic applies to an item of usage binary-char ... float-extended
*> and to an operation that has one as an operand (8.8.1.3).
*>   FL and FS hold the binary value nearest 0.1. By the native rules (docs/conformance/7/DOC-A.1-123.md) a floating-point
*>   operand is compared in binary64, where the literal 0.1 and the item D are that same value: FL equals each, and is not
*>   greater. FS holds the binary32 value, 0.100000001490116..., greater than 0.1.
*>   The same comparison is the EVALUATE pair's, in the first WHEN and in a later one, the condition-name's and the
*>   abbreviated relation's.
*>   D2 / T * T = BL: the quotient has no native operand, so it is the standard intermediate 0.66...6 (32 digits) and the product
*>   is 1.99...98; the comparison has one (BL), so it is native and does not round the product to 31 digits: not equal to 2.
*>   D2 / T * T = D2: no native operand, so the product is rounded to 31 digits when it is compared (8.8.1.3.1.3): equal.
*>   The standard relation stays standard beside a native one in the same statement.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7740A.
OPTIONS.
    ARITHMETIC IS STANDARD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 FL USAGE FLOAT-LONG VALUE 0.1.
   88 FL-TENTH VALUE 0.1.
   88 FL-RANGE VALUE 0.05 THRU 0.1.
01 FS USAGE FLOAT-SHORT VALUE 0.1.
01 D  PIC V9 VALUE 0.1.
01 BL USAGE BINARY-LONG VALUE 2.
01 D2 PIC 9 VALUE 2.
01 T  PIC 9 VALUE 3.
PROCEDURE DIVISION.
MAIN-PARA.
    IF FL = 0.1 DISPLAY "LITERAL    EQ" ELSE DISPLAY "LITERAL    NE" END-IF
    IF FL = D DISPLAY "ITEM       EQ" ELSE DISPLAY "ITEM       NE" END-IF
    IF FL + 0 = 0.1 DISPLAY "EXPRESSION EQ" ELSE DISPLAY "EXPRESSION NE" END-IF
    IF 0.1 = FL DISPLAY "REVERSED   EQ" ELSE DISPLAY "REVERSED   NE" END-IF
    IF FL > D DISPLAY "GREATER    T" ELSE DISPLAY "GREATER    F" END-IF
    IF FS > 0.1 DISPLAY "SHORT      GT" ELSE DISPLAY "SHORT      NOT GT" END-IF
    IF FL > 5 OR = 0.1 DISPLAY "ABBREV     T" ELSE DISPLAY "ABBREV     F" END-IF
    IF FL-TENTH DISPLAY "CONDITION  T" ELSE DISPLAY "CONDITION  F" END-IF
    IF FL-RANGE DISPLAY "RANGE      T" ELSE DISPLAY "RANGE      F" END-IF
    EVALUATE FL
        WHEN 0.1 DISPLAY "EVALUATE   FIRST"
        WHEN OTHER DISPLAY "EVALUATE   OTHER"
    END-EVALUATE
    EVALUATE FL
        WHEN 7 DISPLAY "EVALUATE   7"
        WHEN 0.05 THRU 0.1 DISPLAY "EVALUATE   LATER"
        WHEN OTHER DISPLAY "EVALUATE   OTHER"
    END-EVALUATE
    EVALUATE BL * 1
        WHEN 7 DISPLAY "SUBJECT    7"
        WHEN D2 / T * T DISPLAY "SUBJECT    EQ"
        WHEN OTHER DISPLAY "SUBJECT    NE"
    END-EVALUATE
    IF D2 / T * T = BL DISPLAY "BINARY     EQ" ELSE DISPLAY "BINARY     NE" END-IF
    IF D2 / T * T = D2 DISPLAY "STANDARD   EQ" ELSE DISPLAY "STANDARD   NE" END-IF
    IF FL = 0.1 AND D2 / T * T = D2 DISPLAY "BOTH       T" ELSE DISPLAY "BOTH       F" END-IF
    STOP RUN.
