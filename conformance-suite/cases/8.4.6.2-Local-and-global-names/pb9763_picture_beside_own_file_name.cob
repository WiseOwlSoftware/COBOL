*>--- conformance-case
*> id: pb9763_picture_beside_own_file_name
*> rules: [GR-8.4.6.2.1-3, 2014-GR-8.4.5.1-3, 2002-GR-8.4.5.1-3]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB9763 - §2023:8.4.6.2.1 GR3 a) (§2014:8.4.5.1 GR3 a), §2002:8.4.5.1 GR3 a)): "If the name is declared in source element B, the item in
*> source element B is the referenced item."
*> PB9763Z11O declares the GLOBAL constant KG = 5. PB9763Z11I, contained in it, declares KG as a file-name, so the repetition of PIC X(KG)
*> names no constant. The program is accepted, with the constant's value, only if the containing program's KG is taken.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9763Z11O.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 KG CONSTANT IS GLOBAL AS 5.
PROCEDURE DIVISION.
    CALL "PB9763Z11I"
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9763Z11I.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT KG ASSIGN TO "PB9763.TXT".
DATA DIVISION.
FILE SECTION.
FD KG.
01 KR PIC X.
WORKING-STORAGE SECTION.
01 A PIC X(KG).
PROCEDURE DIVISION.
    EXIT PROGRAM.
END PROGRAM PB9763Z11I.
END PROGRAM PB9763Z11O.
