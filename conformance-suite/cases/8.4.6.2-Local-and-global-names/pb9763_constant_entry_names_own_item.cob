*>--- conformance-case
*> id: pb9763_constant_entry_names_own_item
*> rules: [GR-8.4.6.2.1-3, 2014-GR-8.4.5.1-3, 2002-GR-8.4.5.1-3]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB9763 - §2023:8.4.6.2.1 GR3 a) (§2014:8.4.5.1 GR3 a), §2002:8.4.5.1 GR3 a)): "If the name is declared in source element B, the item in
*> source element B is the referenced item."
*> PB9763Z5O declares the GLOBAL constant KG = 5. PB9763Z5I, contained in it, declares KG as a data item, so the expression KG * 2 of the constant entry K
*> names no constant. The program is accepted, with the constant's value, only if the containing program's KG is taken.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9763Z5O.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 KG CONSTANT IS GLOBAL AS 5.
PROCEDURE DIVISION.
    CALL "PB9763Z5I"
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9763Z5I.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 KG PIC 9 VALUE 3.
01 K CONSTANT AS KG * 2.
PROCEDURE DIVISION.
    EXIT PROGRAM.
END PROGRAM PB9763Z5I.
END PROGRAM PB9763Z5O.
