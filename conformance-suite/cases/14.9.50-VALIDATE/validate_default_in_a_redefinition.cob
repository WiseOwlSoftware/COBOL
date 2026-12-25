*>--- conformance-case
*> id: validate_default_in_a_redefinition
*> rules: [GR-14.9.50.4-10, 2014-GR-14.9.46.3-10, 2002-GR-14.8.46.3-10]
*> flag: {kind: syntax, at: {from: 2002}, why: "The operand and the item its DEFAULT clause names show in the source text."}
*> control: validate_default_in_a_redefinition_control
*> requires: [A.4.14]
*> source-format: free
*>---
*> §2023:14.9.50.4 GR10 (§2014:14.9.46.3 GR10, §2002:14.8.46.3 GR10): the
*> operand shall not contain or overlap an item named in a DEFAULT clause
*> subordinate to it, unless the clause follows the description of that item
*> "within the subordinate items of identifier-1". The DEFAULT clause of A
*> names X1 of RX, which redefines REC: REC overlaps X1, and X1 is not
*> subordinate to it, so the exception does not apply.
IDENTIFICATION DIVISION.
PROGRAM-ID. VALDEFRD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 REC.
   05 A PIC 9 DEFAULT X1 DESTINATION O.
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
