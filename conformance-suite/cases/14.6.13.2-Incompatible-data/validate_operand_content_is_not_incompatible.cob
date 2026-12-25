*>--- conformance-case
*> id: validate_operand_content_is_not_incompatible
*> rules: [2002-GR-14.5.12.2-1, 2014-GR-14.6.12.2-1, 2014-GR-14.6.12.2-2, GR-14.6.13.2-1, GR-14.6.13.2-2]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.12, A.4.14]
*> source-format: free
*>---
*> §2002:14.5.12.2 GR1 (§2014:14.6.12.2 GR1 and GR2, §2023:14.6.13.2 GR1 and GR2): invalid content of a boolean
*> or numeric sending operand sets EC-DATA-INCOMPATIBLE to exist, except when "a sending item is processed in a
*> VALIDATE statement". But the condition "is set to exist for a class condition and a VALIDATE statement when
*> invalid data is detected during item identification", for example of a subscript.
*> B and N hold ZZZ. VALIDATE finds each invalid on format, EC-VALIDATE-FORMAT. The same N in an ADD statement
*> raises EC-DATA-INCOMPATIBLE, and so does the subscript S, which holds a question mark, of the operand of the
*> last VALIDATE statement.
*> A compiler that does not make the exception displays EC-DATA-INCOMPATIBLE for the first two; one that ignores
*> the subscript displays nothing at the end.
>>TURN EC-DATA-INCOMPATIBLE EC-VALIDATE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. VALOCI.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B PIC 1(3).
01 BX REDEFINES B PIC X(3).
01 N PIC 9(3).
01 NX REDEFINES N PIC X(3).
01 T.
   05 V PIC 9 OCCURS 3 VALUE 1.
01 SX PIC X.
01 S REDEFINES SX PIC 9.
01 R PIC 9(4) VALUE 0.
01 EXC PIC X(31).
PROCEDURE DIVISION.
DECLARATIVES.
D1 SECTION.
    USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
D1-P.
    MOVE FUNCTION EXCEPTION-STATUS TO EXC
    DISPLAY "  " EXC
    RESUME AT NEXT STATEMENT.
D2 SECTION.
    USE AFTER EXCEPTION CONDITION EC-VALIDATE.
D2-P.
    MOVE FUNCTION EXCEPTION-STATUS TO EXC
    DISPLAY "  " EXC.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    MOVE "ZZZ" TO BX NX
    MOVE "?" TO SX
    DISPLAY "VALIDATE B"
    VALIDATE B
    DISPLAY "VALIDATE N"
    VALIDATE N
    DISPLAY "ADD N"
    ADD N TO R
    DISPLAY "VALIDATE V (S)"
    VALIDATE V (S)
    DISPLAY "END"
    STOP RUN.
