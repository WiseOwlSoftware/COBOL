*>--- conformance-case
*> id: validate_destination_in_a_redefinition
*> rules: [GR-14.9.50.4-9, 2014-GR-14.9.46.3-9, 2002-GR-14.8.46.3-9]
*> flag: {kind: syntax, at: {from: 2002}, why: "The operand and the item its DESTINATION clause names show in the source text."}
*> control: validate_destination_in_a_redefinition_control
*> requires: [A.4.14]
*> source-format: free
*>---
*> §2023:14.9.50.4 GR9 (§2014:14.9.46.3 GR9, §2002:14.8.46.3 GR9): the operand
*> "shall not contain or overlap any data item specified in a DESTINATION
*> clause" subordinate to it. A of REC names X1, which REC does not contain:
*> it belongs to RX, which redefines REC, so the two overlap.
IDENTIFICATION DIVISION.
PROGRAM-ID. VALDSTRD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 REC.
   05 A PIC 9 DESTINATION X1.
   05 B PIC 9.
01 RX REDEFINES REC.
   05 X0 PIC 9.
   05 X1 PIC 9.
01 O PIC 9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "12" TO REC
    VALIDATE REC *> <<
    DISPLAY REC
    STOP RUN.
