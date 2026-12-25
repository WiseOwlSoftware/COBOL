*>--- conformance-case
*> id: validate_default_in_a_redefinition_control
*> rules: [GR-14.9.50.4-10, 2014-GR-14.9.46.3-10, 2002-GR-14.8.46.3-10]
*> accept: {from: 2002}
*> requires: [A.4.14]
*> source-format: free
*>---
*> The control of validate_default_in_a_redefinition: the DEFAULT clause names
*> an item outside REC and RX.
IDENTIFICATION DIVISION.
PROGRAM-ID. VALDEFRDC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 REC.
   05 A PIC 9 DEFAULT D DESTINATION O.
   05 B PIC 9.
01 RX REDEFINES REC.
   05 X0 PIC 9.
   05 X1 PIC 9.
01 D PIC 9 VALUE 7.
01 O PIC 9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "12" TO REC
    VALIDATE REC *> <<
    DISPLAY REC
    STOP RUN.
