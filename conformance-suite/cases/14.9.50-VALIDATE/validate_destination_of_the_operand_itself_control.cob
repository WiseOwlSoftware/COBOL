*>--- conformance-case
*> id: validate_destination_of_the_operand_itself_control
*> rules: [GR-14.9.50.4-9, 2014-GR-14.9.46.3-9, 2002-GR-14.8.46.3-9]
*> accept: {from: 2002}
*> requires: [A.4.14]
*> source-format: free
*>---
*> The control of validate_destination_of_the_operand_itself: the DESTINATION
*> clause names an item REC does not overlap, and VALIDATE moves 12 to it.
IDENTIFICATION DIVISION.
PROGRAM-ID. VALDSTOWC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 REC PIC 99 DESTINATION OTHER-ITEM.
01 RX REDEFINES REC PIC 99.
01 OTHER-ITEM PIC 99 VALUE 7.
PROCEDURE DIVISION.
MAIN-P.
    MOVE 12 TO REC
    VALIDATE REC *> <<
    IF OTHER-ITEM = 12 DISPLAY "OTHER-ITEM IS 12" ELSE DISPLAY "ANOTHER VALUE" END-IF
    STOP RUN.
