*>--- conformance-case
*> id: validate_default_names_an_item_that_follows_control
*> rules: [GR-14.9.50.4-10, 2014-GR-14.9.46.3-10, 2002-GR-14.8.46.3-10]
*> accept: {from: 2002}
*> requires: [A.4.14]
*> source-format: free
*>---
*> The control of validate_default_names_an_item_that_follows: the DEFAULT
*> clause of B follows the description of A, the item it names, so the
*> exception of the rule applies.
IDENTIFICATION DIVISION.
PROGRAM-ID. VALDEFFWC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 REC.
   05 A PIC 9.
   05 B PIC 9 DEFAULT A DESTINATION O.
01 O PIC 9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "12" TO REC
    VALIDATE REC *> <<
    DISPLAY REC
    STOP RUN.
