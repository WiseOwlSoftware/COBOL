*>--- conformance-case
*> id: picture_editing_extended_sign_algebraic
*> rules: [GR-13.18.40.4-12, RV-15.58.4-2]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> 15.58.4 RV2: "The value returned is equal to the lowest finite algebraic value that may be represented in
*> argument-1." An item whose character-1 is FOR NEGATIVE represents -99 as PIC -99 does.
IDENTIFICATION DIVISION.
PROGRAM-ID. EXTALG.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC T99 EDITING T FOR NEGATIVE IS "m".
01 B PIC -99.
01 R PIC -999.
PROCEDURE DIVISION.
    COMPUTE R = FUNCTION LOWEST-ALGEBRAIC(B)
    DISPLAY R
    COMPUTE R = FUNCTION LOWEST-ALGEBRAIC(A)
    DISPLAY R
    STOP RUN.
