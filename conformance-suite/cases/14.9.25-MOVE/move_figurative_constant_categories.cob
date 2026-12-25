*>--- conformance-case
*> id: move_figurative_constant_categories
*> rules: [GR-14.9.25.4-7, 2014-GR-14.9.24.3-7, 2002-GR-14.8.24.3-5]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.25.4 GR7: "The category of figurative constants when used in the MOVE statement depends on the category of the
*> receiving operand as shown in Table 17". QUOTE, SPACE and ZERO are alphanumeric for an alphanumeric or alphanumeric-edited
*> receiver, national for a national or national-edited one, and ZERO is boolean for a boolean one. ALL literal has the category
*> of its literal. The table of 2002 and 2014 has the same lines.
*> SPACE is alphanumeric for an alphabetic receiver.
*> The value then goes to the receiver by the MOVE of its category: the edited items have their space between two zeros.
*> Fails if a figurative constant has the characters of another category, or if the compiler refuses one of the pairs.
IDENTIFICATION DIVISION.
PROGRAM-ID. MVT1723.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 AQ PIC X(2).
01 NQ PIC N(2).
01 NZ PIC N(3).
01 BZ PIC 1(3) VALUE B"111".
01 AE PIC XBX VALUE "a b".
01 NE PIC NBN VALUE N"a b".
01 NT PIC N(4).
01 AL PIC A(3) VALUE "abc".
01 BT PIC 1(3).
01 NS PIC N(2) VALUE N"ab".
PROCEDURE DIVISION.
MAIN-P.
    MOVE QUOTE TO AQ NQ
    IF AQ = """""" DISPLAY "QUOTE X" ELSE DISPLAY "QUOTE X WRONG" END-IF
    IF NQ = N"""""" DISPLAY "QUOTE N" ELSE DISPLAY "QUOTE N WRONG" END-IF
    MOVE ZERO TO NZ BZ AE NE
    IF NZ = N"000" DISPLAY "ZERO N" ELSE DISPLAY "ZERO N WRONG" END-IF
    IF BZ = B"000" DISPLAY "ZERO 1" ELSE DISPLAY "ZERO 1 WRONG" END-IF
    IF AE = "0 0" DISPLAY "ZERO XBX" ELSE DISPLAY "ZERO XBX WRONG" END-IF
    IF NE = N"0 0" DISPLAY "ZERO NBN" ELSE DISPLAY "ZERO NBN WRONG" END-IF
    MOVE SPACE TO NS NE
    IF NS = N"  " AND NE = N"   " DISPLAY "SPACE N" ELSE DISPLAY "SPACE N WRONG" END-IF
    MOVE SPACE TO AL
    IF AL = "   " DISPLAY "SPACE A" ELSE DISPLAY "SPACE A WRONG" END-IF
    MOVE ALL N"xy" TO NT
    IF NT = N"xyxy" DISPLAY "ALL N" ELSE DISPLAY "ALL N WRONG" END-IF
    MOVE ALL B"10" TO BT
    IF BT = B"101" DISPLAY "ALL B" ELSE DISPLAY "ALL B WRONG" END-IF
    STOP RUN.
