*>--- conformance-case
*> id: pb9763_screen_clauses_name_own_items_beside_container_global_constants
*> rules: [GR-8.4.6.2.1-3, 2014-GR-8.4.5.1-3, 2002-GR-8.4.5.1-3]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB9763 - §2023:8.4.6.2.1 GR3 a) (§2014:8.4.5.1 GR3 a), §2002:8.4.5.1 GR3 a)): "If the name is declared in source element B, the item in
*> source element B is the referenced item."
*> PB9763CO's GLOBAL constants KP and KC are the literal "x", which no LINE, COLUMN or color position takes;
*> PB9763CI's items of the names are integers, so its screen description is a legal one and the program is translated and runs.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9763CO.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 KP CONSTANT IS GLOBAL AS "x".
01 KC CONSTANT IS GLOBAL AS "x".
PROCEDURE DIVISION.
    CALL "PB9763CI"
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9763CI.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 KP PIC 99 VALUE 3.
01 KC PIC 9 VALUE 2.
SCREEN SECTION.
01 S1.
   02 LINE KP COLUMN KP FOREGROUND-COLOR KC VALUE "hi".
PROCEDURE DIVISION.
    EXIT PROGRAM.
END PROGRAM PB9763CI.
END PROGRAM PB9763CO.
