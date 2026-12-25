*>--- conformance-case
*> id: validate_default_of_the_operand_itself
*> rules: [GR-14.9.50.4-10, 2014-GR-14.9.46.3-10, 2002-GR-14.8.46.3-10]
*> flag: {kind: syntax, at: {from: 2002}, why: "The operand and the item its DEFAULT clause names show in the source text."}
*> control: validate_default_of_the_operand_itself_control
*> requires: [A.4.14]
*> source-format: free
*>---
*> §2023:14.9.50.4 GR10 (§2014:14.9.46.3 GR10, §2002:14.8.46.3 GR10): the
*> operand "shall not contain or overlap any data item specified in a DEFAULT
*> clause contained in or subordinate to the description of identifier-1",
*> unless that clause follows, within the operand's subordinate items, the
*> description of the item. REC is elementary and its own clause names RX,
*> which redefines it: RX is no subordinate item of REC, so the exception
*> does not apply. Fails if only the clauses of subordinate items are looked at.
IDENTIFICATION DIVISION.
PROGRAM-ID. VALDEFOW.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 REC PIC 99 DEFAULT RX.
01 RX REDEFINES REC PIC 99.
01 OTHER-ITEM PIC 99 VALUE 7.
PROCEDURE DIVISION.
MAIN-P.
    MOVE 12 TO REC
    VALIDATE REC *> <<
    IF OTHER-ITEM = 7 DISPLAY "OTHER-ITEM IS 7" ELSE DISPLAY "ANOTHER VALUE" END-IF
    STOP RUN.
