*>--- conformance-case
*> id: pb9189_validate_default_names_an_earlier_item
*> rules: [GR-14.9.50.4-10, 2014-GR-14.9.46.3-10, 2002-GR-14.8.46.3-10]
*> accept: {from: 2002}
*> requires: [A.4.14]
*> source-format: free
*>---
*> §2023:14.9.50.4 GR10 (§2014:14.9.46.3 GR10, §2002:14.8.46.3 GR10): the DEFAULT clause of B follows the description of A, the
*> item it names, so the exception of the rule applies. A DEFAULT clause that names an item outside the operand breaks
*> nothing. VALIDATE leaves the items unchanged (§2023:13.18.17.4 GR1), and no item is invalid: all are alphanumeric.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9189B.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 Z PIC X VALUE "Z".
01 REC.
   05 A PIC X DEFAULT Z.
   05 B PIC X DEFAULT A.
PROCEDURE DIVISION.
MAIN.
    MOVE "Q " TO REC
    VALIDATE REC
    DISPLAY "[" REC "]"
    STOP RUN.
