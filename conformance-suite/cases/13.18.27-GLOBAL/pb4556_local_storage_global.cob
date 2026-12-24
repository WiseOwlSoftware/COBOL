*>--- conformance-case
*> id: pb4556_local_storage_global
*> rules: [SR-13.18.27.3-1, GR-13.18.27.4-2, 2014-SR-13.18.27.2-1, 2014-GR-13.18.27.3-2]
*> accept: {from: 2014}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB4556, PB4613. Fails on the fault that record is of: GLOBAL on a level-1 LOCAL-STORAGE item is refused ("GLOBAL
*> not allowed here").
*> The program is legal and prints `11` twice (once in GLB1, once in the contained GLB1-IN).
*> §2023:13.18.27.3: "specified in the file, working-storage, local-storage, or linkage section". Syntax rule 1 b): a level-1
*> data description entry in any of these sections may carry GLOBAL.
*> §2023:13.18.27.4: "A statement in a program contained directly or indirectly within a program that describes a global name
*> may reference that name without describing it again.". General rule 2: GLB1-IN may reference L1.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4556FN.
DATA DIVISION.
LOCAL-STORAGE SECTION.
01 L1 IS GLOBAL PIC 99 VALUE 11.
PROCEDURE DIVISION.
    DISPLAY L1
    CALL "GLB1-IN"
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. GLB1-IN.
PROCEDURE DIVISION.
    DISPLAY L1
    GOBACK.
END PROGRAM GLB1-IN.
END PROGRAM PB4556FN.
