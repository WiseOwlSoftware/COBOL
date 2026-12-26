*>--- conformance-case
*> id: pb9763_picture_beside_own_same_as_member
*> rules: [GR-8.4.6.2.1-3, 2014-GR-8.4.5.1-3, 2002-GR-8.4.5.1-3]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB9763 - §2023:8.4.6.2.1 GR3 a) (§2014:8.4.5.1 GR3 a), §2002:8.4.5.1 GR3 a)): "If the name is declared in source element B, the item in
*> source element B is the referenced item." §2023:13.18.49.4 GR2: "the subject of the entry is a group whose subordinate elements have the same
*> names".
*> PB9763ZCM declares the GLOBAL constant KG = 5. PB9763ZCI, contained in it, describes B as SAME AS G, a GLOBAL group of the outermost program
*> whose subordinate item is KG. KG is then a data item of PB9763ZCI, so the repetition of PIC X(KG) names no constant. The program is accepted,
*> with the constant's value, only if the containing program's KG is taken.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9763ZCO.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G IS GLOBAL.
   02 KG PIC X(5).
PROCEDURE DIVISION.
    CALL "PB9763ZCM"
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9763ZCM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 KG CONSTANT IS GLOBAL AS 5.
PROCEDURE DIVISION.
    CALL "PB9763ZCI"
    EXIT PROGRAM.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9763ZCI.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X(KG).
01 B SAME AS G.
PROCEDURE DIVISION.
    EXIT PROGRAM.
END PROGRAM PB9763ZCI.
END PROGRAM PB9763ZCM.
END PROGRAM PB9763ZCO.
