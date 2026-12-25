*>--- conformance-case
*> id: validate_condition_of_each_invalidity
*> rules: [2002-GR-14.8.46.3-6, 2014-GR-14.9.46.3-6, GR-14.9.50.4-6,
*>    FMT-13.16.2, GR-14.6.13.1.6-T13.156, 2014-GR-14.6.12.1.5-T14.131,
*>    2002-GR-14.5.12.1.5-T14.120, GR-14.6.13.1.6-T13.157,
*>    2014-GR-14.6.12.1.5-T14.132, 2002-GR-14.5.12.1.5-T14.121,
*>    GR-14.6.13.1.6-T13.159, 2014-GR-14.6.12.1.5-T14.134,
*>    2002-GR-14.5.12.1.5-T14.123]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.14]
*> source-format: free
*>---
*> §2002:14.8.46.3 GR6 e) (§2014:14.9.46.3 GR6 e), §2023:14.9.50.4 GR6 e)): "If any of these internal indicators
*> is set to invalid on format, an EC-VALIDATE-FORMAT exception condition is set to exist, if any of these
*> internal indicators is set to invalid on content, an EC-VALIDATE-CONTENT exception condition is set to exist,
*> and if any of these internal indicators is set to invalid on relation, an EC-VALIDATE-RELATION exception
*> condition is set to exist."
*> F holds a letter, C is not numeric as its CLASS clause asks, and the INVALID condition of R is true. The
*> conditions are not fatal: the statement after each VALIDATE is executed. V is valid.
*> A compiler that sets only the condition EC-VALIDATE, or another one of the three, displays its name.
>>TURN EC-VALIDATE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. VCEI.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 F PIC 9(2).
01 FX REDEFINES F PIC X(2).
01 C PIC X(2) CLASS IS NUMERIC.
01 Y PIC X VALUE "Y".
01 R PIC 9(2) INVALID WHEN Y = "Y".
01 V PIC 9(2).
01 EXC PIC X(31).
PROCEDURE DIVISION.
DECLARATIVES.
D SECTION.
    USE AFTER EXCEPTION CONDITION EC-VALIDATE.
D-P.
    MOVE FUNCTION EXCEPTION-STATUS TO EXC
    DISPLAY "  " EXC.
END DECLARATIVES.
M SECTION.
M-P.
    MOVE "1A" TO FX
    MOVE "BC" TO C
    MOVE 12 TO R V
    DISPLAY "FORMAT"
    VALIDATE F
    DISPLAY "CONTENT"
    VALIDATE C
    DISPLAY "RELATION"
    VALIDATE R
    DISPLAY "VALID"
    VALIDATE V
    DISPLAY "END"
    STOP RUN.
