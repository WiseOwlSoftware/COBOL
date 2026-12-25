*>--- conformance-case
*> id: validate_destination_inside_the_operand_control
*> rules: [GR-14.9.50.4-9, 2014-GR-14.9.46.3-9, 2002-GR-14.8.46.3-9]
*> accept: {from: 2002}
*> requires: [A.4.14]
*> source-format: free
*>---
*> The control of validate_destination_inside_the_operand: the DESTINATION
*> clause names an item outside REC, and VALIDATE leaves REC as it is.
IDENTIFICATION DIVISION.
PROGRAM-ID. VALDSTINC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 REC.
   05 A PIC 9 DESTINATION O.
   05 B PIC 9.
01 O PIC 9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "12" TO REC
    VALIDATE REC *> <<
    DISPLAY REC
    STOP RUN.
