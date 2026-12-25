*>--- conformance-case
*> id: pb5745-corresponding-constant-subscript
*> rules: [2002-GR-7.2.11.3-4, 2014-GR-7.3.12.3-4]
*> accept: [2002, 2014]
*> source-format: free
*>---
*> §2002:7.2.11.3 GR4 b: "In an ADD, MOVE, or SUBTRACT statement with
*> the CORRESPONDING phrase, if subscripting with other than a constant
*> is specified on any of the operands, the statement shall be flagged."
*> K is a constant-name, which may stand "anywhere that a format
*> specifies a literal" (§2002:13.9.2 SR2), so the statement is not
*> flagged. The control of flag_85_corresponding_data_item.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5745CS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 K CONSTANT AS 2.
01 G1.
   05 E1 OCCURS 3.
      10 A PIC 9.
01 G2.
   05 E2 OCCURS 3.
      10 A PIC 9.
01  A-E1 PIC X.
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE 4 TO A OF E1 (1)
    MOVE 7 TO A OF E1 (2)
>>FLAG-85 CORRESPONDING ON
    MOVE CORRESPONDING E1 (K) TO E2 (1) *> <<
    MOVE A OF E2 (1) TO A-E1
    DISPLAY A-E1
    STOP RUN.
