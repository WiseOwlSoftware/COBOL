*>--- conformance-case
*> id: pb8115-move-corr-elementary-function
*> rules: [SR-14.9.25.3-12, 2002-SR-14.8.24.2-10, 2014-SR-14.9.24.2-12]
*> source-format: free
*>---
*> The operand of the CORRESPONDING phrase shall reference a group item (§2023:14.9.25.3 SR12; §2014:14.9.24.2 SR12; §2002:14.8.24.2 SR10).
*> An intrinsic function's value is an elementary data item (§2023:15.4).
*> The control is pb8115_corresponding_function_identifier.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8115ME.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T.
   05 B PIC 9(2) VALUE 1.
PROCEDURE DIVISION.
MAIN-P.
    MOVE CORRESPONDING FUNCTION INTEGER(7.5) TO T
    STOP RUN.
END PROGRAM PB8115ME.
