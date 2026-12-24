*>--- conformance-case
*> id: pb4560_inspect_characters_then_all
*> rules: [GR-14.9.22.4-8, 2014-GR-14.9.21.3-8]
*> accept: {from: 2014}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB4560, PB4613. Fails on the fault that record is of: INSPECT TALLYING ... FOR CHARACTERS ... ALL "A" is refused:
*> 'missing value between ALL/LEADING/TRAILING words'.
*> The program is legal and prints `05`. Positions 1-3 (before the first C) are tallied by CHARACTERS; position 4 (the C)
*> matches neither operand; the A's at positions 5 and 7 are tallied by ALL "A": 3 + 2 = 5.
*> §2023:14.9.22.2: the tallying-phrase is `{ identifier-2 FOR { CHARACTERS [after-before-phrase] | ALL {...}... | LEADING
*> {...}... } ... } ...`: the middle ellipsis repeats the selected CHARACTERS / ALL / LEADING phrase for one identifier-2
*> (rendered from the printed page: PDF page 673, printed page 643).
*> §2023:14.9.22.4, general rule 8 e): "If the CHARACTERS phrase is specified, an implied one character operand participates
*> in the cycle ... as if it had been specified by literal-1".
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4560FN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T PIC X(8) VALUE "ABACADAE".
01 C PIC 99 VALUE 0.
PROCEDURE DIVISION.
    INSPECT T TALLYING C FOR CHARACTERS BEFORE INITIAL "C" ALL "A"
    DISPLAY C
    STOP RUN.
