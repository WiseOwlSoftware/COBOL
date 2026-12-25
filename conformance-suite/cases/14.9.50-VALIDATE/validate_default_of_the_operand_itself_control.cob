*>--- conformance-case
*> id: validate_default_of_the_operand_itself_control
*> rules: [GR-14.9.50.4-10, 2014-GR-14.9.46.3-10, 2002-GR-14.8.46.3-10]
*> accept: {from: 2002}
*> requires: [A.4.14]
*> source-format: free
*>---
*> The control of validate_default_of_the_operand_itself: the DEFAULT clause
*> names an item REC does not overlap, whose value VALIDATE leaves as it is.
IDENTIFICATION DIVISION.
PROGRAM-ID. VALDEFOWC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 REC PIC 99 DEFAULT OTHER-ITEM.
01 RX REDEFINES REC PIC 99.
01 OTHER-ITEM PIC 99 VALUE 7.
PROCEDURE DIVISION.
MAIN-P.
    MOVE 12 TO REC
    VALIDATE REC *> <<
    IF OTHER-ITEM = 7 DISPLAY "OTHER-ITEM IS 7" ELSE DISPLAY "ANOTHER VALUE" END-IF
    STOP RUN.
