*>--- conformance-case
*> id: integer_with_more_digits_than_its_comparand
*> rules: [2002-GR-8.8.4.1.1.4-p2, 2014-GR-8.8.4.1.1.4-p2, GR-8.8.4.2.5-p2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2002:8.8.4.1.1.4 (§2014:8.8.4.1.1.4, §2023:8.8.4.2.5): the integer is compared as though it were moved to an item
*> whose length is "the number of digits in the integer", whatever the length of the other operand. So the item and the
*> literal 123 are the three characters 123, equal to a comparand of three characters 123 and not to one of two, 12,
*> which is extended by a space. Both classes of comparand, the integer before and after the relational operator.
*> Fails if the integer is moved to an item of the length of the comparand: its last digit is cut off, and it is equal.
IDENTIFICATION DIVISION.
PROGRAM-ID. INTLONGER.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 D3 PIC 9(3) VALUE 123.
01 X2 PIC X(2) VALUE "12".
01 N2 PIC N(2) VALUE N"12".
01 X3 PIC X(3) VALUE "123".
01 N3 PIC N(3) VALUE N"123".
PROCEDURE DIVISION.
MAIN-P.
    IF D3 = X3 DISPLAY "ITEM = X(3)" ELSE DISPLAY "ITEM NOT = X(3)" END-IF
    IF D3 = X2 DISPLAY "ITEM = X(2)" ELSE DISPLAY "ITEM NOT = X(2)" END-IF
    IF X3 = 123 DISPLAY "X(3) = LITERAL" ELSE DISPLAY "X(3) NOT = LITERAL" END-IF
    IF X2 = 123 DISPLAY "X(2) = LITERAL" ELSE DISPLAY "X(2) NOT = LITERAL" END-IF
    IF D3 = N3 DISPLAY "ITEM = N(3)" ELSE DISPLAY "ITEM NOT = N(3)" END-IF
    IF D3 = N2 DISPLAY "ITEM = N(2)" ELSE DISPLAY "ITEM NOT = N(2)" END-IF
    STOP RUN.
END PROGRAM INTLONGER.
