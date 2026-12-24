*>--- conformance-case
*> id: gr_validate_incompatible_data
*> rules: [GR-14.6.13.2-1, GR-14.6.13.2-2, GR-14.6.13.2-3, 2014-GR-14.6.12.2-1, 2014-GR-14.6.12.2-2,
*>    2014-GR-14.6.12.2-3]
*> accept: {from: 2014}
*> requires: [A.3-17, A.4.12, A.4.14]
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.6.13.2 (§2014:14.6.12.2): content that is not valid for a boolean or a numeric sending item sets EC-DATA-INCOMPATIBLE
*> to exist when the item is referenced (rules 1 and 2), and a NaN in a standard floating-point one sets EC-DATA-NOT-FINITE (rule
*> 3), except, among others, when the item "is processed in a VALIDATE statement". B, N and F hold such content: VALIDATE finds
*> them invalid on format (EC-VALIDATE-FORMAT) and neither condition of EC-DATA is raised. The same N as the sending operand
*> of ADD raises it. "The EC-DATA-INCOMPATIBLE exception condition is set to exist for a class condition and a VALIDATE statement
*> when invalid data is detected during item identification": the subscript S of the operand raises.
>>TURN EC-DATA EC-VALIDATE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. VALINC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B PIC 1(3).
01 BX REDEFINES B PIC X(3).
01 N PIC 9(3).
01 NX REDEFINES N PIC X(3).
01 F USAGE FLOAT-BINARY-64.
01 T.
   05 V PIC 9 OCCURS 3 VALUE 1.
01 SX PIC X.
01 S REDEFINES SX PIC 9.
01 R PIC 9(4) VALUE 0.
PROCEDURE DIVISION.
DECLARATIVES.
D1 SECTION.
    USE AFTER EXCEPTION CONDITION EC-DATA.
D1-P.
    DISPLAY "  " FUNCTION TRIM (FUNCTION EXCEPTION-STATUS)
    RESUME AT NEXT STATEMENT.
D2 SECTION.
    USE AFTER EXCEPTION CONDITION EC-VALIDATE.
D2-P.
    DISPLAY "  " FUNCTION TRIM (FUNCTION EXCEPTION-STATUS).
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    MOVE "ZZZ" TO BX NX
    MOVE "?" TO SX
    SET CONTENT OF F TO FLOAT-NOT-A-NUMBER
    DISPLAY "VALIDATE B"
    VALIDATE B
    DISPLAY "VALIDATE N"
    VALIDATE N
    DISPLAY "VALIDATE F"
    VALIDATE F
    DISPLAY "ADD N"
    ADD N TO R
    DISPLAY "VALIDATE V (S)"
    VALIDATE V (S)
    STOP RUN.
