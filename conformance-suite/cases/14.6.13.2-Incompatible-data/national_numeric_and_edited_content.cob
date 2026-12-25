*>--- conformance-case
*> id: national_numeric_and_edited_content
*> rules: [GR-14.6.13.2-2, 2014-GR-14.6.12.2-2, 2002-GR-14.5.12.2-1, GR-14.6.13.2-4, 2014-GR-14.6.12.2-4,
*>    2002-GR-14.5.12.2-2]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> §2023:14.6.13.2 GR2 (§2014:14.6.12.2 GR2, §2002:14.5.12.2 GR1): incompatible data exists when "the content of that
*> sending operand would evaluate to false in a numeric class condition"; GR4 (§2014:14.6.12.2 GR4, §2002:14.5.12.2 GR2):
*> when the content of a numeric-edited sender of a de-editing MOVE "is not a possible result for any editing operation in
*> that data item". Both items here are of USAGE NATIONAL.
*> NUMERIC: N"1Z3" is no numeric content of PIC 9(3): RAISED. N"123" is: 123 is moved and nothing is raised.
*> EDITED: ZZ9.99 gives no letters: N"AB1.23" is RAISED. N" 12.34" is what it gives for 12.34: that value is moved.
*> A compiler that checks the content of DISPLAY items only prints no RAISED for these items.
>>TURN EC-DATA-INCOMPATIBLE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. NATINCD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G1.
   05 V PIC 9(3) USAGE NATIONAL.
01 G1X REDEFINES G1.
   05 VX PIC N(3).
01 G2.
   05 W PIC ZZ9.99 USAGE NATIONAL.
01 G2X REDEFINES G2.
   05 WX PIC N(6).
01 N PIC 9(3).
01 NE PIC ZZ9.
01 D PIC 9(3)V99.
01 DX PIC 999.99.
PROCEDURE DIVISION.
DECLARATIVES.
D-S SECTION.
    USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
D-P.
    DISPLAY "RAISED"
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
S SECTION.
M.
    DISPLAY "NUMERIC 1Z3"
    MOVE N"1Z3" TO VX
    MOVE V TO N
    DISPLAY "NUMERIC 123"
    MOVE N"123" TO VX
    MOVE V TO N
    MOVE N TO NE
    DISPLAY NE
    DISPLAY "EDITED AB1.23"
    MOVE N"AB1.23" TO WX
    MOVE W TO D
    DISPLAY "EDITED  12.34"
    MOVE N" 12.34" TO WX
    MOVE W TO D
    MOVE D TO DX
    DISPLAY DX
    STOP RUN.
END PROGRAM NATINCD.
