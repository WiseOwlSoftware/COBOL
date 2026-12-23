*>--- conformance-case
*> id: pb5745-corresponding-constant-subscript
*> rules: [2002-GR-7.2.11.3-1, 2002-GR-7.2.11.3-2, 2002-GR-7.2.11.3-4,
*>    2014-GR-7.3.12.3-4]
*> accept: [2002, 2014]
*> source-format: free
*>---
*> kb/Work PB5745. §2002:7.2.11.3 GR4 b flags a CORRESPONDING statement "if subscripting with other than a constant is
*> specified on any of the operands". §2002:13.9.2 SR2 lets a constant-name stand "anywhere that a format specifies a
*> literal", so the subscript K, a constant entry, is a constant and the MOVE CORRESPONDING below is NOT flagged; it
*> moves A of occurrence 2 of E1 (7) to A of occurrence 1 of E2. A warning never changes the result.
*>
*> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN: "7".
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5745CS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 K CONSTANT AS 2.
01 G1.
   05 E1 OCCURS 3.
      10 A PIC 9 VALUE 7.
01 G2.
   05 E2 OCCURS 3.
      10 A PIC 9 VALUE 0.
01  A-E1 PIC X.
PROCEDURE DIVISION.
MAIN-PARA.
>>FLAG-85 CORRESPONDING ON
    MOVE CORRESPONDING E1 (K) TO E2 (1)
    MOVE A OF E2 (1) TO A-E1
    DISPLAY A-E1
    STOP RUN.
