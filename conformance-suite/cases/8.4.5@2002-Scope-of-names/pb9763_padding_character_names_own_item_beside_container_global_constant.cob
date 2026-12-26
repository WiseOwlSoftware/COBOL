*>--- conformance-case
*> id: pb9763_padding_character_names_own_item_beside_container_global_constant
*> rules: [2002-GR-8.4.5.1-3]
*> accept: [2002]
*> requires: [padding-character-removed-2014]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB9763 - §2002:8.4.5.1 GR3 a): "If the name is declared in source element B, the item in
*> source element B is the referenced item."
*> PB9763PO declares the GLOBAL constant KK = 5, which is no one-character
*> alphanumeric literal; PB9763PI's KK is a one-character item, the data-name the PADDING CHARACTER clause admits (§2002:12.3.4.10).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9763PO.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 KK CONSTANT IS GLOBAL AS 5.
PROCEDURE DIVISION.
    CALL "PB9763PI"
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9763PI.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "PB9763PI.DAT" PADDING CHARACTER IS KK.
DATA DIVISION.
FILE SECTION.
FD F.
01 FR PIC X(3).
WORKING-STORAGE SECTION.
01 KK PIC X VALUE "I".
PROCEDURE DIVISION.
    DISPLAY KK
    EXIT PROGRAM.
END PROGRAM PB9763PI.
END PROGRAM PB9763PO.
