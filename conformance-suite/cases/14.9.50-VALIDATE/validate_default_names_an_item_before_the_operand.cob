*>--- conformance-case
*> id: validate_default_names_an_item_before_the_operand
*> rules: [GR-14.9.50.4-10, 2014-GR-14.9.46.3-10, 2002-GR-14.8.46.3-10]
*> flag: {kind: syntax, at: {from: 2002}, why: "The operand and the item its DEFAULT clause names show in the source text."}
*> control: validate_default_names_an_item_before_the_operand_control
*> requires: [A.4.14]
*> source-format: free
*>---
*> §2023:14.9.50.4 GR10 (§2014:14.9.46.3 GR10, §2002:14.8.46.3 GR10): the operand shall not contain or overlap an item
*> named in a DEFAULT clause subordinate to it, "unless that DEFAULT clause follows, within the subordinate items of
*> identifier-1, the description of the data item that the DEFAULT clause references."
*> The DEFAULT clause of X1 names A of REC, which RX redefines: RX overlaps A. The clause follows the description of A
*> in the source text, but A is no subordinate item of RX, so the exception does not apply.
*> Fails if the places in the source text alone decide.
IDENTIFICATION DIVISION.
PROGRAM-ID. VALDEFBO.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 REC.
   05 A PIC 9.
   05 B PIC 9.
01 RX REDEFINES REC.
   05 X0 PIC 9.
   05 X1 PIC 9 DEFAULT A DESTINATION O.
01 O PIC 9.
01 OX REDEFINES O PIC X.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "1 " TO REC
    MOVE "9" TO OX
    VALIDATE RX *> <<
    DISPLAY OX
    STOP RUN.
