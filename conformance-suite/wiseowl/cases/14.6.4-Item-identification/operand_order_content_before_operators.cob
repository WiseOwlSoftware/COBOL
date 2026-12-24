*>--- conformance-case
*> id: operand_order_content_before_operators
*> rules: [GR-14.6.4-p2, 2014-GR-14.6.4-p2, 2002-GR-14.5.4-p2]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> The place of the reading of an operand's content in the order of an
*> evaluation, which the standard leaves open: 14.6.4 orders the
*> identification of the operands, and 14.6.13.2 checks the content of a
*> sending operand when it "is referenced during the execution of a
*> statement" and says no more. WiseOwl COBOL reads the content of each
*> operand where the operand is identified, from left to right, before an
*> operator is performed (docs/conformance/3/D-OPERAND-ORDER.md).
*> BAD is a PIC 9 item that holds "Q" (EC-DATA-INCOMPATIBLE), T(I) is
*> beyond the table (EC-BOUND-SUBSCRIPT) and 1 / Z sets
*> EC-SIZE-ZERO-DIVIDE. In DIVIDE and SUBTRACT the operand written first
*> is evaluated first, whether it is the divisor or the dividend, the
*> subtrahend or the minuend.
>>TURN EC-BOUND EC-SIZE EC-DATA CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. OPORD3.
PROCEDURE DIVISION.
P1.
    CALL "OPORD3M"
    STOP RUN.
END PROGRAM OPORD3.
IDENTIFICATION DIVISION.
PROGRAM-ID. OPORD3M.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION ALL INTRINSIC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 TB.
   05 T PIC 9 OCCURS 3 INDEXED BY X VALUE 2.
01 TC.
   05 C PIC X(2) OCCURS 3 VALUE "ab".
01 I PIC 99 VALUE 4.
01 Z PIC 9 VALUE 0.
01 ONE PIC 9 VALUE 1.
01 R PIC S9(4) VALUE 0.
01 Q PIC S9(4) VALUE 0.
01 W PIC X(8) VALUE "12345678".
01 BX PIC X VALUE "Q".
01 BAD REDEFINES BX PIC 9.
PROCEDURE DIVISION.
DECLARATIVES.
D1 SECTION.
    USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
D1P.
    DISPLAY "  SUBSCRIPT"
    RESUME AT NEXT STATEMENT.
D2 SECTION.
    USE AFTER EXCEPTION CONDITION EC-SIZE.
D2P.
    DISPLAY "  SIZE"
    RESUME AT NEXT STATEMENT.
D3 SECTION.
    USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
D3P.
    DISPLAY "  DATA"
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
M1.
    DISPLAY "01 quotient + content"
    COMPUTE R = 1 / Z + BAD
    DISPLAY "02 content + quotient"
    COMPUTE R = BAD + 1 / Z
    DISPLAY "03 content + item"
    COMPUTE R = BAD + T(I)
    DISPLAY "04 item + content"
    COMPUTE R = T(I) + BAD
    DISPLAY "05 quotient + content + item"
    COMPUTE R = 1 / Z + BAD + T(I)
    DISPLAY "06 SIZE ERROR phrase"
    COMPUTE R = 1 / Z + BAD
        ON SIZE ERROR DISPLAY "  PHRASE"
    END-COMPUTE
    DISPLAY "07 IF quotient > content"
    IF 1 / Z > BAD DISPLAY "  TRUE" ELSE DISPLAY "  FALSE" END-IF
    DISPLAY "08 ADD GIVING"
    ADD BAD T(I) GIVING R
    DISPLAY "09 DIVIDE content INTO item"
    DIVIDE BAD INTO T(I) GIVING R
    DISPLAY "10 DIVIDE item INTO content"
    DIVIDE T(I) INTO BAD GIVING R
    DISPLAY "11 DIVIDE item BY content"
    DIVIDE T(I) BY BAD GIVING R
    DISPLAY "12 DIVIDE item INTO content, two receivers"
    DIVIDE T(I) INTO BAD GIVING R Q
    DISPLAY "13 DIVIDE content INTO item REMAINDER"
    DIVIDE BAD INTO T(I) GIVING R REMAINDER Q
    DISPLAY "14 SUBTRACT content FROM item"
    SUBTRACT BAD FROM T(I) GIVING R
    DISPLAY "15 SUBTRACT item FROM content"
    SUBTRACT T(I) FROM BAD GIVING R
    DISPLAY "16 MULTIPLY item BY content"
    MULTIPLY T(I) BY BAD GIVING R
    GOBACK.
END PROGRAM OPORD3M.
