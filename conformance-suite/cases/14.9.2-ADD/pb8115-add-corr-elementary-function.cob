*>--- conformance-case
*> id: pb8115-add-corr-elementary-function
*> rules: [SR-14.9.2.3-6, 2002-SR-14.8.2.2-6, 2014-SR-14.9.2.2-6]
*> source-format: free
*>---
*> The operand of the CORRESPONDING phrase shall reference a group item (§2023:14.9.2.3 SR6; §2014:14.9.2.2 SR6; §2002:14.8.2.2 SR6).
*> An intrinsic function's value is an elementary data item (§2023:15.4).
*> The control is pb8115_corresponding_function_identifier.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8115AE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T.
   05 B PIC 9(2) VALUE 1.
PROCEDURE DIVISION.
MAIN-P.
    ADD CORRESPONDING FUNCTION INTEGER(7.5) TO T
    STOP RUN.
END PROGRAM PB8115AE.
