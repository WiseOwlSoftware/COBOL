*>--- conformance-case
*> id: validate_default_names_an_item_before_the_operand_control
*> rules: [GR-14.9.50.4-10, 2014-GR-14.9.46.3-10, 2002-GR-14.8.46.3-10]
*> accept: {from: 2002}
*> requires: [A.4.14]
*> source-format: free
*>---
*> The control of validate_default_names_an_item_before_the_operand: the DEFAULT clause of X1 names
*> X0, a subordinate item of RX whose description it follows (§2023:14.9.50.4 GR10). X1 holds a space, so its
*> destination O gets the default value, 1 (§2023:13.18.17.4 GR1a and GR2).
IDENTIFICATION DIVISION.
PROGRAM-ID. VALDEFBOC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 REC.
   05 A PIC 9.
   05 B PIC 9.
01 RX REDEFINES REC.
   05 X0 PIC 9.
   05 X1 PIC 9 DEFAULT X0 DESTINATION O.
01 O PIC 9.
01 OX REDEFINES O PIC X.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "1 " TO REC
    MOVE "9" TO OX
    VALIDATE RX *> <<
    DISPLAY OX
    STOP RUN.
